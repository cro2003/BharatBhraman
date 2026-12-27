from unittest.mock import patch

from pymongo.errors import ServerSelectionTimeoutError

from app import create_app


def _get_healthz(**ping):
    with patch("app.routes.core.client") as client, patch("app.log_api_request") as log, patch("app.Session"):
        client.admin.command.configure_mock(**ping)
        response = create_app().test_client().get("/healthz")
    log.assert_not_called()
    return response


def test_healthy_when_mongo_answers():
    assert _get_healthz(return_value={"ok": 1}).status_code == 200


def test_unhealthy_when_mongo_is_down():
    response = _get_healthz(side_effect=ServerSelectionTimeoutError("down"))
    assert response.status_code == 503
    assert response.get_json()["code"] == "DB_UNAVAILABLE"
