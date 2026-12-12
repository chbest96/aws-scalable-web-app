from flask import Flask
import socket

application = Flask(__name__)

@application.route('/')
def home():
    return f'''<html><head><title>AWS Final Project</title></head>
<body style="font-family:Arial;text-align:center;padding:60px;">
<h1>AWS Scalable Web Application - Version 2</h1>
<h2>CISN 73A Final Project</h2>
<p>Developed by Chenmengyi Huang</p>
<p>Deployment: AWS Elastic Beanstalk</p>
<p>Application Version: 2.0</p>
<p>Server: {socket.gethostname()}</p>
<p>Application Status: Running</p>
</body></html>'''

@application.route('/health')
def health():
    return 'OK', 200
