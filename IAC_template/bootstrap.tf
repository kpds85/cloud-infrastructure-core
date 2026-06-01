# This resource dynamically writes a custom installer script onto your local workspace machine
resource "local_file" "onprem_bootstrap_script" {
  filename = "${path.cwd}/provision-${var.env_name}-device.sh"
  content  = <<-EOT
    #!/bin/bash
    echo "========================================================="
    echo "Starting Greengrass Provisioning for Environment: ${var.env_name}"
    echo "========================================================="

    # 1. Download official AWS Greengrass Nucleus runtime (FIXED URL)
    curl -s https://d2s8p88vqu9w66.cloudfront.net/releases/greengrass-nucleus-latest.zip > greengrass-nucleus-latest.zip
    
    # Ensure unzip is installed on the local onprem device
    if ! command -v unzip &> /dev/null; then
        echo "unzip command not found. Installing..."
        sudo apt-get update && sudo apt-get install -y unzip
    fi

    unzip -o greengrass-nucleus-latest.zip -d GreengrassCore

    # 2. Execute provisioning against your IaC infrastructure resources created
    # Ensure you have your AWS CLI credentials exported in your terminal before running this 
    sudo -E java -Droot="/greengrass/v2" -jar ./GreengrassCore/lib/Greengrass.jar \
      --init-config ./GreengrassCore/config.yaml \
      --component-default-user ggc_user:ggc_group \
      --provision true \
      --thing-name "Laptop-OnPrem-${var.env_name}" \
      --thing-group-name "${var.env_name}-edge-fleet" \
      --aws-region "us-east-1" \
      --setup-system-service true \
      --deploy-dev-tools true \
      --tes-role-name "${var.env_name}-GreengrassTESExecutionRole" \
      --tes-role-alias-name "${var.env_name}-GreengrassTESRoleAlias"

    # 3. Provision the local disk directories as required during development
    echo "Configuring filesystem paths and user permissions..."
    
    # Setup images folder
    sudo mkdir -p /var/greengrass/images
    sudo chmod 777 /var/greengrass/images
    sudo chown -R ggc_user:ggc_group /var/greengrass/images
    
    # Setup streams folder
    sudo mkdir -p /var/greengrass/streams
    sudo chmod 700 /var/greengrass/streams 
    sudo chown -R ggc_user:ggc_group /var/greengrass/streams

    # FIX: Add the unprivileged Greengrass service user to the host's Docker engine group.
    # Without this, DockerApplicationManager cannot execute 'docker run' as ggc_user.
    if getent group docker > /dev/null; then
        echo "Adding ggc_user to the docker group..."
        sudo usermod -aG docker ggc_user
        
        # Force the local Docker daemon to pick up group membership changes instantly
        sudo systemctl restart docker || true
    else
        echo "WARNING: Docker group not found. Ensure Docker is installed on this machine!"
    fi

    echo "Provisioning complete! Device has joined target group and is ready to ingest configurations."
  EOT
}
