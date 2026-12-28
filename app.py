# WARNING: This app is vulnerable ON PURPOSE for a security demo.
# Never run it on a real server or copy this code into a real project.

import subprocess

from flask import Flask, request

app = Flask(__name__)

# VULNERABILITY 1: a hardcoded secret.
# This key is FAKE. It was made up for this demo and opens nothing.
API_KEY = "q7Xv2LmR9tKc4WzB8nHd3YpF6sJg5QaE"


@app.route("/")
def home():
    return "Hello! This is my DevSecOps demo app."


@app.route("/ping")
def ping():
    host = request.args.get("host", "127.0.0.1")

    # VULNERABILITY 2: command injection.
    # The visitor's text is glued straight into a system command.
    result = subprocess.run(
        "ping -c 1 " + host, shell=True, capture_output=True, text=True
    )
    return result.stdout