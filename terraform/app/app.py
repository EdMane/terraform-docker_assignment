from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def index():
    return jsonify(message="Hello from Flask behind Nginx")


@app.route("/health")
def health():
    return jsonify(status="ok"), 200