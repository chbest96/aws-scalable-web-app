#!/bin/bash
set -eux

dnf install -y python3 python3-pip

mkdir -p /opt/final-app

python3 -m venv /opt/final-app/venv
/opt/final-app/venv/bin/pip install flask gunicorn

cat > /opt/final-app/application.py <<'EOF'
from flask import Flask
import socket

application = Flask(__name__)

@application.route("/")
def home():
    return f"""
    <html>
    <head>
        <title>AWS Final Project</title>
    </head>
    <body style="font-family:Arial;text-align:center;padding:60px;">
        <h1>AWS Scalable Web Application</h1>
        <h2>CISN 73A Final Project</h2>
        <p>Developed by Chenmengyi Huang</p>
        <p>Server: {socket.gethostname()}</p>
        <p>Application Status: Running</p>
    </body>
    </html>
    """

@application.route("/health")
def health():
    return "OK", 200
EOF

cat > /etc/systemd/system/final-app.service <<'EOF'
[Unit]
Description=AWS Final Project Web Application
After=network-online.target

[Service]
User=ec2-user
WorkingDirectory=/opt/final-app
ExecStart=/opt/final-app/venv/bin/gunicorn --workers 2 --bind 0.0.0.0:80 application:application
AmbientCapabilities=CAP_NET_BIND_SERVICE
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now final-app
