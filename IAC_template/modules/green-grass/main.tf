# -----------------------------------------------------------------------------
# Greengrass Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Deploy Greengrass runtime, Stream Manager SDK, and AI model components to plant devices.
#   - Enable efficient upload of telemetry/images and reliable download of AI models.
#
# Responsibilities:
#   - Define Greengrass groups for plant devices.
#   - Configure Greengrass components (Stream Manager, AI model deployment).
#   - Create Greengrass deployments to push components to devices.
#   - Manage Stream Manager settings (buffer size, retry policy, destinations).
#
# Integration:
#   - Devices run Greengrass runtime with Stream Manager SDK.
#   - Stream Manager buffers, batches, and retries uploads to S3.
#   - Greengrass components pull AI models from S3/ECR using presigned URLs or IAM role alias.
#   - IoT Core provides trust/authentication for all device communications.