import hashlib
import json
import os
import tempfile
import unittest

from publish_release import publish

MISSING = (255, "An error occurred (404) when calling the HeadObject operation: Not Found")
NO_KEY = (255, "An error occurred (NoSuchKey) when calling the GetObject operation")


class FakeBucket:
    def __init__(self, objects=None, broken=None):
        self.objects = dict(objects or {})
        self.uploads = []
        self.broken = broken

    def __call__(self, command, *args):
        key = args[args.index("--key") + 1]
        if self.broken == command:
            return 255, "An error occurred (403): Forbidden"
        if command == "head-object":
            return (0, "") if key in self.objects else MISSING
        if command == "get-object":
            if key not in self.objects:
                return NO_KEY
            with open(args[-1], "wb") as file:
                file.write(self.objects[key])
            return 0, ""
        with open(args[args.index("--body") + 1], "rb") as file:
            self.objects[key] = file.read()
        self.uploads.append(key)
        return 0, ""


class PublishTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.apk = os.path.join(directory.name, "app.apk")
        with open(self.apk, "wb") as file:
            file.write(b"apk-bytes")

    def release(self, bucket, code=10000, minimum=1):
        return publish(
            self.apk, "1.0.0", code, "releases/anidraw", "bucket", "https://files.test",
            {"minVersionCode": minimum, "notes": ["Catatan"]}, run=bucket,
        )

    def test_uploads_the_apk_before_latest_json(self):
        bucket = FakeBucket()
        info = self.release(bucket)
        self.assertEqual(
            bucket.uploads,
            ["releases/anidraw/v1.0.0/anidraw-1.0.0.apk", "releases/anidraw/latest.json"],
        )
        self.assertEqual(info["sha256"], hashlib.sha256(b"apk-bytes").hexdigest())
        self.assertEqual(info["sizeBytes"], 9)
        self.assertEqual(info["apkUrl"], "https://files.test/releases/anidraw/v1.0.0/anidraw-1.0.0.apk")
        self.assertEqual(json.loads(bucket.objects["releases/anidraw/latest.json"]), info)

    def assert_refused(self, bucket, **kwargs):
        with self.assertRaises(SystemExit):
            self.release(bucket, **kwargs)
        self.assertEqual(bucket.uploads, [])

    def test_never_overwrites_a_published_apk(self):
        self.assert_refused(FakeBucket({"releases/anidraw/v1.0.0/anidraw-1.0.0.apk": b"old"}))

    def test_never_moves_latest_backwards(self):
        self.assert_refused(FakeBucket({"releases/anidraw/latest.json": b'{"versionCode": 10100}'}))

    def test_stops_when_r2_cannot_be_checked(self):
        self.assert_refused(FakeBucket(broken="head-object"))
        self.assert_refused(FakeBucket(broken="get-object"))

    def test_rejects_a_minimum_newer_than_the_release(self):
        self.assert_refused(FakeBucket(), minimum=10001)


if __name__ == "__main__":
    unittest.main()
