import os

import mysql.connector
from flask import Flask, jsonify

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
    connection = connect()
    try:
        cursor = connection.cursor(dictionary=True)
        cursor.execute(sql, parameters)
        return cursor.fetchall()
    finally:
        connection.close()


def execute(sql, parameters=()):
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
    service = Flask(name)
    service.json.ensure_ascii = False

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
    return jsonify(status="ok", error="", **extra)


def error(message, http_status):
    return jsonify(status="error", error=message), http_status
