#!/bin/bash

set -e

echo "======================================"
echo "   AUTOMATED DEVOPS SERVER SETUP"
echo "======================================"

# Update package lists
echo "[1/8] Updating packages..."
sudo apt update

# Install dependencies
echo "[2/8] Installing required packages..."
sudo apt install -y python3 python3-venv python3-pip nginx ufw

# Create dedicated service user
echo "[3/8] Creating service user..."

if ! id devopsuser >/dev/null 2>&1; then
    sudo useradd --system --no-create-home \
    --shell /usr/sbin/nologin devopsuser
fi

# Prepare deployment directory
echo "[4/8] Preparing application..."

sudo mkdir -p /opt/company-app

sudo cp app/app.py /opt/company-app/

if [ -f requirements.txt ]; then
    sudo cp requirements.txt /opt/company-app/
fi

sudo chown -R devopsuser:devopsuser /opt/company-app

# Create virtual environment
echo "[5/8] Installing Python dependencies..."

if [ ! -x /opt/company-app/venv/bin/python ]; then
    sudo python3 -m venv /opt/company-app/venv
fi

if [ -f /opt/company-app/requirements.txt ]; then
    sudo /opt/company-app/venv/bin/pip install \
    -r /opt/company-app/requirements.txt
else
    sudo /opt/company-app/venv/bin/pip install flask
fi

# Create application configuration
sudo mkdir -p /etc/company-app

sudo bash -c 'cat > /etc/company-app/app.env <<EOF
APP_HOST=127.0.0.1
APP_PORT=5000
EOF'

sudo chown root:root /etc/company-app/app.env
sudo chmod 600 /etc/company-app/app.env
# Configure systemd
echo "[6/8] Configuring systemd..."

sudo tee /etc/systemd/system/devops-app.service > /dev/null <<'EOF'
[Unit]
Description=Company Infrastructure Flask Application
After=network.target

[Service]
User=devopsuser
Group=devopsuser
WorkingDirectory=/opt/company-app
EnvironmentFile=/etc/company-app/app.env
Environment="PATH=/opt/company-app/venv/bin"
ExecStart=/opt/company-app/venv/bin/python /opt/company-app/app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now devops-app


# Configure Nginx
echo "[7/8] Configuring Nginx..."

sudo tee /etc/nginx/sites-available/company-app > /dev/null <<'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

sudo ln -sfn /etc/nginx/sites-available/company-app \
/etc/nginx/sites-enabled/company-app

sudo rm -f /etc/nginx/sites-enabled/default

sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx

# Configure firewall rules
echo "[8/8] Configuring firewall rules..."

sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

echo ""
echo "======================================"
echo "     DEVOPS SETUP COMPLETED!"
echo "======================================"

echo "Application Status:"
sudo systemctl is-active devops-app

echo "Nginx Status:"
sudo systemctl is-active nginx

echo ""
echo "Testing application..."

curl -fsS http://127.0.0.1/health

echo ""
echo "Setup completed successfully!"
