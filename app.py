import ipaddress
import os
import subprocess

from flask import Flask, request

app = Flask(__name__)

# FIX 1: the key now comes from outside the code, so it never reaches GitHub.
API_KEY = os.environ.get("API_KEY", "")


@app.route("/")
def home():
    return "Hello! This is my DevSecOps demo app."


@app.route("/ping")
def ping():
    # FIX 2: only accept a real IPv4 address, such as 127.0.0.1.
    try:
        address = ipaddress.IPv4Address(request.args.get("host", "127.0.0.1"))
    except ValueError:
        return "Please enter a valid IPv4 address.", 400

    # FIX 3: send a list of separate words and never use a shell.
    result = subprocess.run(
        ["ping", "-c", "1", "-W", "2", str(address)],
        capture_output=True,
        text=True,
        timeout=5,
    )
    return result.stdout