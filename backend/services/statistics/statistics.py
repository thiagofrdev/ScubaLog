import database

service = database.create_service(
    "statistics", "Web service with numbers about a user's logbook"
)


# Before, the app calculated these numbers from the whole list in memory. Now
# the logbook arrives one page at a time, so the database calculates them.
@service.get("/statistics/<int:user_id>")
def get_statistics(user_id):
    totals = database.query(
        "SELECT COUNT(*) AS totalDives, "
        "IFNULL(SUM(bottom_time_minutes), 0) AS totalBottomMinutes, "
        "IFNULL(MAX(max_depth_meters), 0) AS maxDepthMeters, "
        "IFNULL(AVG(max_depth_meters), 0) AS averageDepthMeters "
        "FROM dives WHERE owner_id = %s",
        (user_id,),
    )[0]
    # SUM of an INT column comes back as Decimal: turn it into a plain number
    totals["totalBottomMinutes"] = int(totals["totalBottomMinutes"])

    last_dive = database.query(
        "SELECT DATE_FORMAT(date, '%Y-%m-%d') AS date, location FROM dives "
        "WHERE owner_id = %s ORDER BY date DESC, id DESC LIMIT 1",
        (user_id,),
    )

    # Location that appears most often. On a tie, the most recent one wins.
    favorite_spot = database.query(
        "SELECT location, COUNT(*) AS count FROM dives WHERE owner_id = %s "
        "GROUP BY location ORDER BY count DESC, MAX(date) DESC LIMIT 1",
        (user_id,),
    )

    totals["lastDive"] = last_dive[0] if last_dive else None
    totals["favoriteSpot"] = favorite_spot[0] if favorite_spot else None
    return totals


if __name__ == "__main__":
    service.run(debug=True, host="0.0.0.0", port=5000)
