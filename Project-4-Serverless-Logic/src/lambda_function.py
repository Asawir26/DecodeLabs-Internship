def lambda_handler(event, context):
    """
    Cost Calculator API backend.

    Accepts an event payload containing two integers (num1, num2),
    calculates their sum, and returns a JSON-serializable response.

    Parameters:
        event (dict): Incoming payload, e.g. {"num1": 7, "num2": 3}
        context (LambdaContext): Runtime information provided by AWS
                                  (e.g. remaining execution time). Unused here.

    Returns:
        dict: {"Sum": <int>}
    """
    num1 = event.get('num1')
    num2 = event.get('num2')
    total = num1 + num2
    return {"Sum": total}
