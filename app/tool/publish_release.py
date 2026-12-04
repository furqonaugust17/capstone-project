#!/usr/bin/env python3
"""Uploads a signed APK to R2, then points latest.json at it."""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

APK_TYPE = "application/vnd.android.package-archive"


def aws(*args):
    """Runs `aws s3api ...` against R2; returns (exit code, stderr)."""
    endpoint = f"https://{os.environ['R2_ACCOUNT_ID']}.r2.cloudflarestorage.com"
    result = subprocess.run(
        ["aws", "s3api", *args, "--endpoint-url", endpoint],
        capture_output=True,
        text=True,
    )
    return result.returncode, result.stderr


def is_missing(stderr):
    # Anything else (bad token, network) must stop the release.
    return "(404)" in stderr or "NoSuchKey" in stderr


def manifest(apk, name, code, apk_url, release):
    minimum = release["minVersionCode"]
    notes = release["notes"]
    if not isinstance(minimum, int) or not 1 <= minimum <= code:
        raise SystemExit(f"minVersionCode harus 1..{code}, bukan {minimum!r}")
    if not notes or not all(isinstance(n, str) and n.strip() for n in notes):
        raise SystemExit("release.json: notes harus daftar teks yang tidak kosong")
    with open(apk, "rb") as file:
        data = file.read()
    return {
        "versionName": name,
        "versionCode": code,
        "minVersionCode": minimum,
        "apkUrl": apk_url,
        "sizeBytes": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
        "releasedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "notes": notes,
    }


def publish(apk, name, code, folder, bucket, public_url, release, run=aws):
    apk_key = f"{folder}/v{name}/anidraw-{name}.apk"
    latest_key = f"{folder}/latest.json"
    info = manifest(apk, name, code, f"{public_url}/{apk_key}", release)

    status, error = run("head-object", "--bucket", bucket, "--key", apk_key)
    if status == 0:
        raise SystemExit(f"Versi {name} sudah pernah diunggah: {apk_key}")
    if not is_missing(error):
        raise SystemExit(f"Gagal memeriksa {apk_key}: {error.strip()}")

    with tempfile.TemporaryDirectory() as directory:
        current = os.path.join(directory, "current.json")
        status, error = run("get-object", "--bucket", bucket, "--key", latest_key, current)
        if status == 0:
            with open(current, encoding="utf-8") as file:
                published = json.load(file)["versionCode"]
            if published >= code:
                raise SystemExit(f"latest.json sudah di versionCode {published}, rilis {code} ditolak")
        elif not is_missing(error):
            raise SystemExit(f"Gagal membaca {latest_key}: {error.strip()}")

        latest = os.path.join(directory, "latest.json")
        with open(latest, "w", encoding="utf-8") as file:
            json.dump(info, file, ensure_ascii=False, indent=2)

        # latest.json goes last, so it never points at a missing APK.
        for key, body, extra in [
            (apk_key, apk, [
                "--content-type", APK_TYPE,
                "--cache-control", "public, max-age=31536000, immutable",
                "--content-disposition", f'attachment; filename="anidraw-{name}.apk"',
            ]),
            (latest_key, latest, [
                "--content-type", "application/json; charset=utf-8",
                "--cache-control", "no-cache",
            ]),
        ]:
            status, error = run("put-object", "--bucket", bucket, "--key", key, "--body", body, *extra)
            if status != 0:
                raise SystemExit(f"Gagal mengunggah {key}: {error.strip()}")
    return info


if __name__ == "__main__":
    apk_path, version_name, version_code, release_folder = sys.argv[1:5]
    with open("release.json", encoding="utf-8") as release_file:
        release_info = json.load(release_file)
    result = publish(
        apk_path,
        version_name,
        int(version_code),
        release_folder,
        os.environ["R2_BUCKET_NAME"],
        os.environ["RELEASE_PUBLIC_URL"].rstrip("/"),
        release_info,
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))
