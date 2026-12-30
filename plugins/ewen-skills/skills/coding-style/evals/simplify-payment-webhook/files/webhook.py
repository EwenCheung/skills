import hashlib
import hmac
import json

SECRET = b"test-secret"
orders = {"A1": {"amount": 500, "paid": False, "log": []}}
seen_events = set()


def format_money(cents):
    return f"${cents / 100:.2f}"


class SignatureVerifier:
    def __init__(self, secret):
        self.secret = secret

    def verify(self, body, signature):
        expected = hmac.new(self.secret, body, hashlib.sha256).hexdigest()
        return hmac.compare_digest(expected, signature)


class EventParser:
    def parse(self, body):
        if body is None:
            return None
        data = json.loads(body)
        if data is None:
            return None
        return data


def should_process(event):
    if event is not None:
        if "id" in event:
            if event["id"] not in seen_events:
                return True
            else:
                return False
        else:
            return False
    else:
        return False


def mark_paid(order, amount):
    if order is not None:
        order["paid"] = True
        order["log"].append("paid " + format_money(amount))


def mark_mismatch(order, amount):
    if order is not None:
        order["log"].append("expected " + format_money(order["amount"]) + ", got " + format_money(amount))


def handle_webhook(body, signature):
    """Called by the web framework with the raw body and the signature header."""
    verifier = SignatureVerifier(SECRET)
    if verifier.verify(body, signature):
        parser = EventParser()
        event = parser.parse(body)
        if should_process(event):
            seen_events.add(event["id"])
            order = orders.get(event["order_id"])
            if order is not None:
                if order["amount"] == event["amount"]:
                    mark_paid(order, event["amount"])
                    return 200
                else:
                    mark_mismatch(order, event["amount"])
                    return 409
            else:
                return 404
        else:
            return 200
    else:
        return 401
