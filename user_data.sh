#!/bin/bash
# user_data.sh - Bootstrap the application server

# Update system packages
yum update -y

# Install SSM Agent (for Amazon Linux 2 / RHEL based systems)
yum install -y amazon-ssm-agent

# Enable and start SSM Agent
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

# Install web server and application dependencies
yum install -y httpd php php-mysqlnd

# Configure the application
cat > /var/www/html/index.php << 'APPEOF'
<?php
$db_host = getenv('DB_HOST');
echo "<h1>Three-Tier App</h1>";
echo "<p>Server: " . gethostname() . "</p>";
echo "<p>Database: " . $db_host . "</p>";
?>
APPEOF

# Create a health check endpoint
cat > /var/www/html/health << 'HEALTHEOF'
OK
HEALTHEOF

# Set database connection as environment variable
echo "DB_HOST=${db_host}" >> /etc/environment
echo "DB_NAME=${db_name}" >> /etc/environment

# Reload environment variables
source /etc/environment

# Start and enable Apache
systemctl enable httpd
systemctl start httpd