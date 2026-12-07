import json

from app.handler import add, lambda_handler


def test_add():
    assert add(2, 3) == 5


def test_handler_status():
    assert lambda_handler({}, None)["statusCode"] == 200


def test_handler_body():
    body = json.loads(lambda_handler({}, None)["body"])
    assert body["total"] == 5
