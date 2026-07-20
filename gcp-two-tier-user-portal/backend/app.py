import os
from datetime import datetime, timedelta, timezone
from functools import wraps

import jwt
from bson import ObjectId
from flask import Flask, jsonify, request
from flask_cors import CORS
from pymongo import MongoClient
from werkzeug.security import check_password_hash, generate_password_hash

app = Flask(__name__)
CORS(app)

MONGO_URI = os.getenv("MONGO_URI", "mongodb://127.0.0.1:27017/")
MONGO_DB = os.getenv("MONGO_DB", "gcp_user_portal")
JWT_SECRET = os.getenv("JWT_SECRET", "change-this-secret-in-production")

mongo_client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=5000)
db = mongo_client[MONGO_DB]
users = db.users
files = db.files


def token_required(handler):
    @wraps(handler)
    def decorated(*args, **kwargs):
        auth_header = request.headers.get("Authorization", "")

        if not auth_header.startswith("Bearer "):
            return jsonify({"message": "Authentication token is missing"}), 401

        token = auth_header.split(" ", 1)[1]

        try:
            payload = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
            user = users.find_one({"_id": ObjectId(payload["user_id"])})
        except (jwt.InvalidTokenError, KeyError, TypeError):
            return jsonify({"message": "Invalid or expired token"}), 401
        except Exception:
            return jsonify({"message": "Authentication failed"}), 401

        if not user:
            return jsonify({"message": "User not found"}), 404

        return handler(user, *args, **kwargs)

    return decorated


@app.get("/api/health")
def health():
    try:
        mongo_client.admin.command("ping")
        return jsonify({
            "status": "healthy",
            "service": "private-backend-api",
            "database": "connected"
        })
    except Exception:
        return jsonify({
            "status": "unhealthy",
            "database": "disconnected"
        }), 503


@app.post("/api/login")
def login():
    payload = request.get_json(silent=True) or {}
    email = payload.get("email", "").strip().lower()
    password = payload.get("password", "")

    if not email or not password:
        return jsonify({"message": "Email and password are required"}), 400

    user = users.find_one({"email": email})

    if not user or not check_password_hash(user["password_hash"], password):
        return jsonify({"message": "Invalid email or password"}), 401

    token = jwt.encode(
        {
            "user_id": str(user["_id"]),
            "exp": datetime.now(timezone.utc) + timedelta(hours=8)
        },
        JWT_SECRET,
        algorithm="HS256"
    )

    return jsonify({
        "message": "Login successful",
        "token": token
    })


@app.get("/api/profile")
@token_required
def profile(current_user):
    return jsonify({
        "user": {
            "id": str(current_user["_id"]),
            "name": current_user["name"],
            "email": current_user["email"],
            "role": current_user.get("role", "User")
        }
    })


@app.get("/api/files")
@token_required
def get_files(current_user):
    user_files = files.find(
        {"user_id": current_user["_id"]},
        {"_id": 0, "user_id": 0}
    ).sort("uploaded_at", -1)

    response = []
    for file_document in user_files:
        uploaded_at = file_document.get("uploaded_at")
        if isinstance(uploaded_at, datetime):
            uploaded_at = uploaded_at.strftime("%d %b %Y, %I:%M %p")

        response.append({
            **file_document,
            "uploaded_at": uploaded_at
        })

    return jsonify({"files": response})




@app.post("/api/signup")
def signup():
    payload = request.get_json(silent=True) or {}

    name = payload.get("name", "").strip()
    email = payload.get("email", "").strip().lower()
    password = payload.get("password", "")

    if not name or not email or not password:
        return jsonify({"message": "All fields are required"}), 400

    if users.find_one({"email": email}):
        return jsonify({"message": "User already exists"}), 409

    users.insert_one({
        "name": name,
        "email": email,
        "password_hash": generate_password_hash(password),
        "role": "User"
    })

    return jsonify({"message": "User created successfully"}), 201

@app.errorhandler(404)
def not_found(_error):
    return jsonify({"message": "API endpoint not found"}), 404


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
