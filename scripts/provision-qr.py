"""Prints the QR payload that sets a new or reset Android phone up with Paladin as its owner (Strong tier).

On the phone's first setup screen, tap six times in one spot, scan the code, and Android downloads the APK
from the URL, checks it was signed with the same key as this one, and makes Paladin the device owner.

    python scripts/provision-qr.py path/to/paladin.apk https://example.com/paladin.apk [qr.png]

The QR image needs the `qrcode` package (pip install qrcode[pil]); without it, paste the printed JSON into
any QR maker.
"""
import base64
import glob
import json
import os
import re
import subprocess
import sys


def apksigner():
    sdk = os.environ.get("ANDROID_HOME") or os.path.join(os.environ.get("LOCALAPPDATA", ""), "Android", "Sdk")
    found = sorted(glob.glob(os.path.join(sdk, "build-tools", "*", "apksigner.bat")) + glob.glob(os.path.join(sdk, "build-tools", "*", "apksigner")))
    if not found:
        sys.exit("apksigner not found: install the Android SDK build-tools or set ANDROID_HOME")
    return found[-1]


def signature_checksum(apk):
    out = subprocess.run([apksigner(), "verify", "--print-certs", apk], capture_output=True, text=True, check=True).stdout
    m = re.search(r"Signer #1 certificate SHA-256 digest: ([0-9a-f]{64})", out)
    if not m:
        sys.exit("couldn't read the APK's signing certificate:\n" + out)
    return base64.urlsafe_b64encode(bytes.fromhex(m.group(1))).decode().rstrip("=")


def main():
    if len(sys.argv) < 3 or not sys.argv[2].startswith("https://"):
        sys.exit(__doc__)
    apk, url = sys.argv[1], sys.argv[2]
    payload = {
        "android.app.extra.PROVISIONING_DEVICE_ADMIN_COMPONENT_NAME": "com.amrogad.paladin/.Admin",
        "android.app.extra.PROVISIONING_DEVICE_ADMIN_PACKAGE_DOWNLOAD_LOCATION": url,
        "android.app.extra.PROVISIONING_DEVICE_ADMIN_SIGNATURE_CHECKSUM": signature_checksum(apk),
        "android.app.extra.PROVISIONING_LEAVE_ALL_SYSTEM_APPS_ENABLED": True,
    }
    text = json.dumps(payload)
    print(text)
    if len(sys.argv) > 3:
        try:
            import qrcode
        except ImportError:
            sys.exit("pip install qrcode[pil] for the image; the JSON above works in any QR maker")
        qrcode.make(text).save(sys.argv[3])
        print("saved", sys.argv[3])


if __name__ == "__main__":
    main()
