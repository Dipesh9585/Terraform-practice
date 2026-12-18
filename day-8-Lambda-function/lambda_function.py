import json

def lambda_handler(event, context):
    print("S3 Event Received!")
    print(json.dumps(event))
    bucket = event["detail"]["bucket"]["name"]
    object_key = event["detail"]["object"]["key"]
    print("Bucket Name:", bucket)
    print("Uploaded File:", object_key)
    return {
        "statusCode": 200,
        "body": json.dumps({
            "message": "S3 file uploaded successfully",
            "bucket": bucket,
            "file": object_key
        })
    }