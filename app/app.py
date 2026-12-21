import os
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def home():
    return """
    <h1>Company Infrastructure Management</h1>
    <p>Welcome to our deployed application!</p>
    <p>Server Status: Running</p>
    """

@app.route('/health')
def health():
    return jsonify({"status": "healthy"})
@app.route('/info')
def info():
    return jsonify({
        "application": "Company Infrastructure Management",
        "version": "1.0",
        "status": "running"
    })

@app.route('/system-info')
def system_info():
    import platform
    import os

    return jsonify({
        "operating_system": platform.system(),
        "python_version": platform.python_version(),
        "processor": platform.processor(),
        "hostname": platform.node()
    })

if __name__ == '__main__':
    host = os.getenv("APP_HOST", "127.0.0.1")
    port = int(os.getenv("APP_PORT", 5000))

    app.run(host=host, port=port)
