from flask import request

import database

service = database.create_service("users", "Web service that logs the users in")


# Body: {"email": "...", "password": "..."}. The password goes in the body,
# never in the URL (URLs end up in logs).
# Answers the user (id, name, email) or 401 when the credentials are wrong.
@service.post("/login")
def login():
    data = request.get_json(silent=True) or {}
    email = str(data.get("email", "")).strip().lower()
    password = str(data.get("password", ""))

    # The database only has the SHA-256 hash of the password, so the typed
    # password is hashed by MySQL (SHA2) and the two hashes are compared
    users = database.query(
        "SELECT id, name, email FROM users "
        "WHERE email = %s AND password_hash = SHA2(%s, 256)",
        (email, password),
    )
    if not users:
        return database.error("invalid email or password", 401)
    return users[0]


if __name__ == "__main__":
    service.run(debug=True, host="0.0.0.0", port=5000)
