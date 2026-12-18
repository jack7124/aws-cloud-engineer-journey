"""Run from the repository root with python -m unittest discover -s tests."""

import json
import os
import runpy
import unittest
from unittest.mock import patch

import pymysql


class PropertyLiteTests(unittest.TestCase):
    def setUp(self):
        config = {
            "host": "localhost", "port": 3306, "dbname": "propertylite",
            "username": "demo", "password": "",
        }
        with patch.dict(os.environ, {"DB_SECRET": json.dumps(config)}):
            app = runpy.run_path("propertylite/app.py")["app"]
        app.testing = True
        self.client = app.test_client()
        self.connect = self.enterContext(patch("pymysql.connect"))
        connection = self.connect.return_value.__enter__.return_value
        self.cursor = connection.cursor.return_value.__enter__.return_value
        self.row = {"L_ListingID": "DEMO_MI_002", "L_City": "Detroit"}
        self.cursor.fetchall.return_value = [self.row]

    def test_health_without_database(self):
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json["status"], "ok")
        self.connect.assert_not_called()

    def test_collection(self):
        response = self.client.get("/properties")
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.is_json)
        self.assertEqual(response.json, [self.row])
        sql, params = self.cursor.execute.call_args.args
        self.assertIn("ORDER BY L_ListingID LIMIT 50", sql)
        self.assertEqual(params, [])

    def test_city(self):
        response = self.client.get("/properties?city=Detroit")
        self.assertEqual(response.json, [self.row])
        sql, params = self.cursor.execute.call_args.args
        self.assertIn("WHERE L_City = %s", sql)
        self.assertEqual(params, ["Detroit"])

    def test_listing(self):
        response = self.client.get("/properties/DEMO_MI_002")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, self.row)
        sql, params = self.cursor.execute.call_args.args
        self.assertIn("WHERE L_ListingID = %s", sql)
        self.assertNotIn("DEMO_MI_002", sql)
        self.assertEqual(params, ["DEMO_MI_002"])

    def test_missing(self):
        self.cursor.fetchall.return_value = []
        response = self.client.get("/properties/DEMO_MI_MISSING")
        self.assertEqual(response.status_code, 404)
        self.assertEqual(response.json, {"error": "not found"})

    def test_database_failure(self):
        self.connect.side_effect = pymysql.OperationalError(2003, "test failure")
        with self.assertLogs(level="ERROR"):
            response = self.client.get("/properties")
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.json, {"error": "Database temporarily unavailable"})

    def test_city_is_bound_as_data(self):
        city = "O'Brien"
        self.client.get("/properties", query_string={"city": city})
        sql, params = self.cursor.execute.call_args.args
        self.assertNotIn(city, sql)
        self.assertEqual(params, [city])
