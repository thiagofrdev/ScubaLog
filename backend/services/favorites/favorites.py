import database

service = database.create_service(
    "favorites", "Web service with the favorite dives of each user"
)


@service.get("/favorites/<int:user_id>")


def get_favorites(user_id):
    rows = database.query(
        "SELECT dive_id FROM favorites WHERE user_id = %s ORDER BY dive_id",
        (user_id,),
    )
    return [row["dive_id"] for row in rows]


@service.post("/favorite/<int:user_id>/<int:dive_id>")


def add_favorite(user_id, dive_id):
    try:
        database.execute(
            "INSERT INTO favorites (user_id, dive_id) VALUES (%s, %s) "
            "ON DUPLICATE KEY UPDATE dive_id = dive_id",
            (user_id, dive_id),
        )
        return database.ok()
    except Exception:
        return database.error("error favoriting the dive", 500)


@service.delete("/favorite/<int:user_id>/<int:dive_id>")


def remove_favorite(user_id, dive_id):
    try:
        database.execute(
            "DELETE FROM favorites WHERE user_id = %s AND dive_id = %s",
            (user_id, dive_id),
        )
        return database.ok()
    except Exception:
        return database.error("error removing the favorite", 500)


if __name__ == "__main__":
    service.run(debug=True, host="0.0.0.0", port=5000)
