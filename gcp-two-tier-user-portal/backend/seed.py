import os
from datetime import datetime, timezone

from pymongo import MongoClient
from werkzeug.security import generate_password_hash

MONGO_URI = os.getenv("MONGO_URI", "mongodb://127.0.0.1:27017/")
MONGO_DB = os.getenv("MONGO_DB", "gcp_user_portal")

client = MongoClient(MONGO_URI)
db = client[MONGO_DB]

email = "rohit@example.com"

user = db.users.find_one({"email": email})

if not user:
    user_id = db.users.insert_one({
        "name": "Rohit Kumar",
        "email": email,
        "password_hash": generate_password_hash("Password@123"),
        "role": "DevOps Engineer",
        "created_at": datetime.now(timezone.utc)
    }).inserted_id
else:
    user_id = user["_id"]

if db.files.count_documents({"user_id": user_id}) == 0:
    db.files.insert_many([
        {
            "user_id": user_id,
            "file_name": "gcp-architecture.pdf",
            "file_type": "PDF",
            "file_size": "2.4 MB",
            "status": "Available",
            "uploaded_at": datetime.now(timezone.utc)
        },
        {
            "user_id": user_id,
            "file_name": "terraform-main.tf",
            "file_type": "Terraform",
            "file_size": "18 KB",
            "status": "Available",
            "uploaded_at": datetime.now(timezone.utc)
        },
        {
            "user_id": user_id,
            "file_name": "deployment-notes.txt",
            "file_type": "Text",
            "file_size": "6 KB",
            "status": "Available",
            "uploaded_at": datetime.now(timezone.utc)
        }
    ])

print("Database seed completed.")
print("Login: rohit@example.com / Password@123")
