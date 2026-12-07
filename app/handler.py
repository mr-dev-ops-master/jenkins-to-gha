import json


def add(a, b):
    return a + b


def lambda_handler(event, context):
    total = add(2, 3)
    return {"statusCode": 200, "body": json.dumps({"total": total, "source": "gha-demo-v2"})}
