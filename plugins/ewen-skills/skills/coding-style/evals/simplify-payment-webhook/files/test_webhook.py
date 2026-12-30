import hashlib
import hmac
import json
import unittest

import webhook


def send(event):
    body = json.dumps(event).encode()
    signature = hmac.new(webhook.SECRET, body, hashlib.sha256).hexdigest()
    return webhook.handle_webhook(body, signature)


class WebhookTest(unittest.TestCase):
    def setUp(self):
        webhook.orders["A1"] = {"amount": 500, "paid": False, "log": []}
        webhook.seen_events.clear()

    def test_marks_paid(self):
        self.assertEqual(send({"id": "e1", "order_id": "A1", "amount": 500}), 200)
        self.assertTrue(webhook.orders["A1"]["paid"])
        self.assertEqual(webhook.orders["A1"]["log"], ["paid $5.00"])

    def test_wrong_amount(self):
        self.assertEqual(send({"id": "e2", "order_id": "A1", "amount": 100}), 409)
        self.assertFalse(webhook.orders["A1"]["paid"])
        self.assertEqual(webhook.orders["A1"]["log"], ["expected $5.00, got $1.00"])


if __name__ == "__main__":
    unittest.main()
