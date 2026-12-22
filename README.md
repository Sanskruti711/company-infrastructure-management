# Company Infrastructure Management - Updated Documentation
=======
# Company Infrastructure Management - DevOps Project

## Project Overview

This project demonstrates the deployment and management
of a simple Flask web application using Linux and DevOps tools.

## Technologies Used

- Ubuntu Linux
- Python
- Flask
- Nginx
- systemd
- Bash scripting
- Git and GitHub
- UFW Firewall
- SSH

## Architecture

User
  |
  v
Nginx (Port 80)
  |
  v
Flask Application (Port 5000)
  |
  v
Health Endpoint (/health)

## Project Structure

app/          Flask application
config/       Configuration examples
docs/         Documentation
logs/         Monitoring logs
scripts/      Monitoring scripts
setup.sh      Automated server setup
requirements.txt Python dependencies

## Deployment

Clone the repository:

git clone https://github.com/Sanskruti711/company-infrastructure-management.git

Navigate into the project:

cd company-infrastructure-management

Run the setup script:

bash setup.sh

## Health Check

curl http://localhost/health

Expected response:

{"status":"healthy"}

## Monitoring

Run:

./scripts/monitor.sh

The script checks CPU, memory, disk usage,
application health and service status.

## Security

- Dedicated Linux service user
- SSH key authentication
- Password authentication disabled
- UFW firewall rules
- Restricted application permissions

## Troubleshooting

Refer to docs/troubleshooting.md.

## Author

Sanskruti Sonawane
