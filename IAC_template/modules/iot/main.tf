# -----------------------------------------------------------------------------
# IoT Core Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide device identity and trust for Greengrass core devices.
#   - Enforce TLS authentication via X.509 certificates issued by AWS IoT CA.
#
# Responsibilities:
#   - Create IoT Things and Thing Groups for plant devices.
#   - Generate and attach IoT certificates for device authentication.
#   - Define IoT policies with least-privilege publish/subscribe permissions.
#   - Configure IoT Role Alias for devices to fetch temporary IAM credentials.

# 1. Fetch the unique AWS IoT Endpoints for this account
data "aws_iot_endpoint" "data_ats" { endpoint_type = "iot:Data-ATS" }
data "aws_iot_endpoint" "credential_provider" { endpoint_type = "iot:CredentialProvider" }

# 2. Register the Physical Device (The Thing)
resource "aws_iot_thing" "this" {
  name = "${var.thing_name}-${var.env}"
}

# 3. Create a Group (Best practice for future model deployments to multiple devices)
resource "aws_iot_thing_group" "this" {
  name = "${var.thing_name}-group-${var.env}"
}

resource "aws_iot_thing_group_membership" "this" {
  thing_group_name = aws_iot_thing_group.this.name
  thing_name       = aws_iot_thing.this.name
}

# 4. Generate X.509 Certificates (The Device's "Passport")
resource "aws_iot_certificate" "this" {
  active = true
}

# 5. Link the Passport (Certificate) to the Device (Thing)
resource "aws_iot_thing_principal_attachment" "this" {
  principal = aws_iot_certificate.this.arn
  thing     = aws_iot_thing.this.name
}

# 6. Create the "Role Alias" - This acts as the bridge to IAM
resource "aws_iot_role_alias" "this" {
  alias    = "PlantS3RoleAlias-${var.env}"
  role_arn = var.role_arn
}

# 7. IoT Policy: Defines what the device can do within the IoT service
resource "aws_iot_policy" "greengrass_core" {
  name = "GreengrassCorePolicy-${var.env}"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        # Allows the device to exchange its cert for S3 credentials
        Action   = "iot:AssumeRoleWithCertificate"
        Effect   = "Allow"
        Resource = aws_iot_role_alias.this.arn
      },
      {
        # Basic connectivity required for Greengrass management
        Action   = ["iot:Connect", "iot:Publish", "iot:Subscribe", "iot:Receive", "greengrass:*"]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# 8. Attach the Policy to the Certificate
resource "aws_iot_policy_attachment" "this" {
  policy = aws_iot_policy.greengrass_core.name
  target = aws_iot_certificate.this.arn
}

# ---------------------------------------------------------------------------
# AUTOMATION: Create the Handover Files locally for the Engineer
# ---------------------------------------------------------------------------

# Creates the actual cert files in a folder named after the environment
resource "local_file" "device_cert" {
  content  = aws_iot_certificate.this.certificate_pem
  filename = "../../outputs/${var.env}/certs/device.pem.crt"
}

resource "local_file" "private_key" {
  content  = aws_iot_certificate.this.private_key
  filename = "../../outputs/${var.env}/certs/private.pem.key"
}

# Creates a ready-to-use config file for the Greengrass installer
resource "local_file" "config_yaml" {
  filename = "../../outputs/${var.env}/config/config.yaml"
  content  = <<EOF
---
system:
  certificateFilePath: "/greengrass/v2/certs/device.pem.crt"
  privateKeyPath: "/greengrass/v2/certs/private.pem.key"
  rootpath: "/greengrass/v2"
  thingName: "${var.thing_name}-${var.env}"
services:
  aws.greengrass.Nucleus:
    componentType: "NUCLEUS"
    configuration:
      awsRegion: "${var.region}"
      iotRoleAlias: "${aws_iot_role_alias.this.alias}"
      iotDataEndpoint: "${data.aws_iot_endpoint.data_ats.endpoint_address}"
      iotCredEndpoint: "${data.aws_iot_endpoint.credential_provider.endpoint_address}"
EOF
}
