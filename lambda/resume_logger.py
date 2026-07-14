import json, os, datetime

def handler(event, context):
    """Resume-site visitor logger. Writes a structured event to CloudWatch Logs.
    Demonstrates a minimal, permission-scoped Lambda."""
    record = {
        "ts": datetime.datetime.utcnow().isoformat() + "Z",
        "event": "page_view",
        "bucket": os.environ.get("BUCKET", "resume-bucket"),
        "source_ip": (event or {}).get("requestContext", {})
                      .get("identity", {}).get("sourceIp", "unknown"),
    }
    print(json.dumps(record))
    return {"statusCode": 200, "body": json.dumps({"logged": True})}
