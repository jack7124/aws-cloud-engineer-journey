import json
import os
from pathlib import Path

import pymysql
from flask import Flask, jsonify, request

app = Flask(__name__)

DB_CONFIG = json.loads(os.environ["DB_SECRET"])

CA_BUNDLE = Path(__file__).with_name("global-bundle.pem")


def get_connection():
    """Create an encrypted MySQL connection."""

    host = DB_CONFIG["host"]
    port = int(DB_CONFIG["port"])

    local_tunnel = os.environ.get("LOCAL_TUNNEL") == "true"

    if local_tunnel:
        host = "127.0.0.1"
        port = 3307

    return pymysql.connect(
        host=host,
        port=port,
        user=DB_CONFIG["username"],
        password=DB_CONFIG["password"],
        database=DB_CONFIG["dbname"],
        cursorclass=pymysql.cursors.DictCursor,
        connect_timeout=5,
        read_timeout=10,
        write_timeout=10,
        ssl_ca=str(CA_BUNDLE),
        ssl_verify_cert=True,
        ssl_verify_identity=not local_tunnel,
    )


def load_properties(city=None, listing_id=None):
    """Retrieve property records from RDS."""

    query = """
        SELECT
            L_ListingID,
            L_City,
            L_State,
            L_Class,
            L_Type_,
            L_SystemPrice,
            L_Status,
            YearBuilt,
            MainLevelBedrooms,
            BathroomsHalf
        FROM rets_property
    """

    parameters = []

    if listing_id:
        query += " WHERE L_ListingID = %s"
        parameters.append(listing_id)

    elif city:
        query += " WHERE L_City = %s"
        parameters.append(city)

    query += " ORDER BY L_ListingID LIMIT 50"

    with get_connection() as connection:
        with connection.cursor() as cursor:
            cursor.execute(query, parameters)
            return cursor.fetchall()


@app.route("/health")
def health():
    return jsonify({
        "status": "ok",
        "version": "2.0"
    })


@app.route("/properties")
def list_properties():
    city = request.args.get("city")

    rows = load_properties(city=city)

    return jsonify(rows)


@app.route("/properties/<listing_id>")
def get_property(listing_id):
    rows = load_properties(listing_id=listing_id)

    if not rows:
        return jsonify({"error": "not found"}), 404

    return jsonify(rows[0])


@app.errorhandler(pymysql.MySQLError)
def database_error(error):
    app.logger.error(
        "Database operation failed: %s",
        type(error).__name__
    )

    return jsonify({
        "error": "Database temporarily unavailable"
    }), 503


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8080)
