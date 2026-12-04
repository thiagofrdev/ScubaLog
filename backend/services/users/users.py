from flask import request

import database

service = database.create_service("users", "Web service that logs the users in")


@service.post("/login")


def login():
    data = request.get_json(silent=True) or {}
    email = str(data.get("email", "")).strip().lower()
    password = str(data.get("password", ""))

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
