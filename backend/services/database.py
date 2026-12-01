# Code shared by the four services: MySQL access and the basic Flask setup.
import os

import mysql.connector
from flask import Flask, jsonify

# Inside docker-compose the database is reached by its hostname, "database",
# on port 3306. To run a service outside Docker, use DATABASE_HOST=localhost
# and DATABASE_PORT=5106.
SETTINGS = {
    "host": os.environ.get("DATABASE_HOST", "database"),
    "port": int(os.environ.get("DATABASE_PORT", "3306")),
    "user": os.environ.get("DATABASE_USER", "root"),
    "password": os.environ.get("DATABASE_PASSWORD", "admin"),
    "database": os.environ.get("DATABASE_NAME", "scubalog"),
}


def connect():
    return mysql.connector.connect(**SETTINGS)


def query(sql, parameters=()):
    """Runs a SELECT and returns a list of dictionaries (one per row)."""
    connection = connect()
    try:
        cursor = connection.cursor(dictionary=True)
        # The values go in "parameters" (marked with %s in the SQL) instead of
        # being glued to the string: the connector escapes them, which avoids
        # SQL injection.
        cursor.execute(sql, parameters)
        return cursor.fetchall()
    finally:
        connection.close()


def execute(sql, parameters=()):
    """Runs an INSERT/UPDATE/DELETE. Undoes it if something goes wrong.
    Returns the cursor, so the caller can read lastrowid."""
    connection = connect()
    try:
        cursor = connection.cursor()
        cursor.execute(sql, parameters)
        connection.commit()
        return cursor
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()


def create_service(name, description):
    """Flask app with the routes every service has: GET / (information)
    and GET /available (answers 200 when the service is running)."""
    service = Flask(name)
    service.json.ensure_ascii = False  # keeps accents readable in the JSON

    # Lets the app also call the service when it runs in the browser
    # (flutter run -d chrome)
    @service.after_request
    def allow_cors(response):
        response.headers["Access-Control-Allow-Origin"] = "*"
        response.headers["Access-Control-Allow-Headers"] = "Content-Type"
        response.headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, DELETE"
        return response

    @service.get("/")
    def info():
        return jsonify(description=description, author="Thiago Ferreira Ribeiro")

    @service.get("/available")
    def available():
        return "", 200

    return service


def ok(**extra):
    """Answer of the write operations, like in class: status + error."""
    return jsonify(status="ok", error="", **extra)


def error(message, http_status):
    return jsonify(status="error", error=message), http_status
