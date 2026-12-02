from flask import request

import database

service = database.create_service(
    "dives", "Web service with the public dives and each user's logbook"
)

# Column in the database -> key in the JSON. The app keeps reading the same
# keys it used to read from the old JSON files (maxDepthMeters, gasType...).
FIELDS = [
    ("location", "location"),
    ("date", "date"),
    ("max_depth_meters", "maxDepthMeters"),
    ("bottom_time_minutes", "bottomTimeMinutes"),
    ("notes", "notes"),
    ("water_temp_celsius", "waterTempCelsius"),
    ("visibility_meters", "visibilityMeters"),
    ("gas_type", "gasType"),
    ("tank_size_liters", "tankSizeLiters"),
    ("start_pressure_bar", "startPressureBar"),
    ("end_pressure_bar", "endPressureBar"),
    ("buddy", "buddy"),
    ("equipment", "equipment"),
    ("weight_kg", "weightKg"),
    ("sea_conditions", "seaConditions"),
]
REQUIRED = ["location", "date", "maxDepthMeters", "bottomTimeMinutes"]

SELECT_DIVES = (
    "SELECT dives.id, dives.owner_id AS ownerId, dives.diver_name AS diverName, "
    "dives.location, DATE_FORMAT(dives.date, '%Y-%m-%d') AS date, "
    "dives.max_depth_meters AS maxDepthMeters, "
    "dives.bottom_time_minutes AS bottomTimeMinutes, dives.notes, "
    "dives.water_temp_celsius AS waterTempCelsius, "
    "dives.visibility_meters AS visibilityMeters, dives.gas_type AS gasType, "
    "dives.tank_size_liters AS tankSizeLiters, "
    "dives.start_pressure_bar AS startPressureBar, "
    "dives.end_pressure_bar AS endPressureBar, dives.buddy, dives.equipment, "
    "dives.weight_kg AS weightKg, dives.sea_conditions AS seaConditions, "
    "dives.image "
    "FROM dives "
)


# ---------------------------------------------------------------------------
# Lists (lazy-loading: the app asks for one page at a time)
# ---------------------------------------------------------------------------

# Public feed (Explore), paginated by cursor: up to "page_size" dives with id
# greater than "last_id". Use last_id = 0 for the first page and then the id
# of the last dive received.
@service.get("/public/<int:last_id>/<int:page_size>")
def get_public_dives(last_id, page_size):
    dives = database.query(
        SELECT_DIVES
        + "WHERE dives.owner_id IS NULL AND dives.id > %s "
        + "ORDER BY dives.id ASC LIMIT %s",
        (last_id, page_size),
    )
    return dives


# Same feed, only with the dives the user marked as favorite.
@service.get("/public/<int:last_id>/<int:page_size>/favorites/<int:user_id>")
def get_favorite_public_dives(last_id, page_size, user_id):
    dives = database.query(
        SELECT_DIVES
        + "JOIN favorites ON favorites.dive_id = dives.id AND favorites.user_id = %s "
        + "WHERE dives.owner_id IS NULL AND dives.id > %s "
        + "ORDER BY dives.id ASC LIMIT %s",
        (user_id, last_id, page_size),
    )
    return dives


# Logbook of a user, most recent dive first. As it is ordered by date and not
# by id, the cursor does not work here: it is paginated with OFFSET (skip the
# dives already received) and LIMIT (page size).
@service.get("/logbook/<int:user_id>/<int:offset>/<int:page_size>")
def get_logbook(user_id, offset, page_size):
    dives = database.query(
        SELECT_DIVES
        + "WHERE dives.owner_id = %s "
        + "ORDER BY dives.date DESC, dives.id DESC LIMIT %s OFFSET %s",
        (user_id, page_size, offset),
    )
    return dives


@service.get("/dive/<int:dive_id>")
def get_dive(dive_id):
    dives = database.query(SELECT_DIVES + "WHERE dives.id = %s", (dive_id,))
    if not dives:
        return database.error("dive not found", 404)
    return dives[0]


# ---------------------------------------------------------------------------
# Create, edit and delete (only the owner's logbook dives)
# ---------------------------------------------------------------------------

def read_dive_from_body():
    """Reads the dive sent as JSON in the request body.
    Returns (values, error message)."""
    data = request.get_json(silent=True) or {}
    for key in REQUIRED:
        if data.get(key) in (None, ""):
            return None, f"missing field: {key}"
    # Empty optional fields are saved as NULL
    values = [data.get(key) if data.get(key) != "" else None for _, key in FIELDS]
    return values, None


def dive_belongs_to(dive_id, owner_id):
    rows = database.query(
        "SELECT id FROM dives WHERE id = %s AND owner_id = %s", (dive_id, owner_id)
    )
    return len(rows) > 0


# Body: the dive as JSON (same keys returned by the GET routes).
@service.post("/dive/<int:owner_id>")
def add_dive(owner_id):
    values, message = read_dive_from_body()
    if message:
        return database.error(message, 400)

    columns = ", ".join(column for column, _ in FIELDS)
    marks = ", ".join(["%s"] * len(FIELDS))
    try:
        cursor = database.execute(
            f"INSERT INTO dives (owner_id, {columns}) VALUES (%s, {marks})",
            [owner_id] + values,
        )
        # The database chooses the id (AUTO_INCREMENT) and the app gets it back
        return database.ok(id=cursor.lastrowid)
    except Exception:
        return database.error("error saving the dive", 500)


@service.put("/dive/<int:owner_id>/<int:dive_id>")
def update_dive(owner_id, dive_id):
    if not dive_belongs_to(dive_id, owner_id):
        return database.error("dive not found in this logbook", 404)

    values, message = read_dive_from_body()
    if message:
        return database.error(message, 400)

    changes = ", ".join(f"{column} = %s" for column, _ in FIELDS)
    try:
        database.execute(
            f"UPDATE dives SET {changes} WHERE id = %s AND owner_id = %s",
            values + [dive_id, owner_id],
        )
        return database.ok()
    except Exception:
        return database.error("error saving the dive", 500)


# The favorites of this dive are removed by the database (ON DELETE CASCADE).
@service.delete("/dive/<int:owner_id>/<int:dive_id>")
def delete_dive(owner_id, dive_id):
    if not dive_belongs_to(dive_id, owner_id):
        return database.error("dive not found in this logbook", 404)

    try:
        database.execute(
            "DELETE FROM dives WHERE id = %s AND owner_id = %s", (dive_id, owner_id)
        )
        return database.ok()
    except Exception:
        return database.error("error deleting the dive", 500)


if __name__ == "__main__":
    service.run(debug=True, host="0.0.0.0", port=5000)
