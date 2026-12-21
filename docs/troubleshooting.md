# Troubleshooting Documentation

## Issue 1: Nginx 502 Bad Gateway

### Problem
The application returned a 502 Bad Gateway error.

### Diagnosis
Checked the application service using:

sudo systemctl status devops-app

The service was unable to start because its configured application
path was incorrect and the deployment directory was not populated.

### Solution
Copied the Flask application into /opt/company-app,
corrected the systemd service configuration,
and restarted the service.

### Verification

sudo systemctl status devops-app
curl http://localhost/health

Expected response:

{"status":"healthy"}

## Issue 2: Incorrect Python Dependencies

### Problem
The requirements file contained unrelated ROS2 dependencies.

### Diagnosis
Inspected requirements.txt and found packages
unrelated to the Flask application.

### Solution
Replaced the dependency list with the required Flask dependency.

### Verification

pip install -r requirements.txt

The Flask application started successfully.

## Issue 3: GitHub Authentication Failure

### Problem
GitHub rejected password authentication during git push.

### Solution
Generated a Personal Access Token with repository permissions
and used it instead of the account password.

### Verification
Successfully pushed the project to GitHub.
