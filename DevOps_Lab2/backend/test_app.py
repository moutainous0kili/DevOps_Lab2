import unittest
from unittest.mock import patch

from app import app


class AppTests(unittest.TestCase):
    def setUp(self):
        app.config["TESTING"] = True
        self.client = app.test_client()

    def test_empty_note_is_rejected(self):
        with patch("app.db") as database:
            response = self.client.post(
                "/api/notes", json={"text": "   "}
            )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(
            response.get_json()["error"], "text is required"
        )
        database.assert_not_called()

    def test_health_with_available_database(self):
        with patch("app.db") as database:
            response = self.client.get("/api/health")

            connection = database.return_value.__enter__.return_value
            connection.execute.assert_called_once_with("SELECT 1")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["status"], "ok")

    def test_health_with_unavailable_database(self):
        with patch("app.db", side_effect=ConnectionError("Unavailable")):
            response = self.client.get("/api/health")

        self.assertEqual(response.status_code, 500)
        self.assertEqual(response.get_json()["status"], "error")


if __name__ == "__main__":
    unittest.main()