#!/usr/bin/env python3
"""
Configures generated iOS Podfile / Info.plist inside mobile_flutter/
for firebase_core, firebase_messaging, and flutter_local_notifications.
"""
from pathlib import Path
import re

root = Path.cwd()
podfile = root / "ios" / "Podfile"
info_plist = root / "ios" / "Runner" / "Info.plist"

if podfile.exists():
    text = podfile.read_text(encoding="utf-8")
    if re.search(r"#?\s*platform\s*:ios,\s*'[^']+'", text):
        text = re.sub(
            r"#?\s*platform\s*:ios,\s*'[^']+'",
            "platform :ios, '14.0'",
            text,
            count=1,
        )
    else:
        text = "platform :ios, '14.0'\n" + text
    podfile.write_text(text, encoding="utf-8")
    print(f"Patched iOS Podfile minimum deployment target to 14.0: {podfile}")

if info_plist.exists():
    plist = info_plist.read_text(encoding="utf-8")
    if "UIBackgroundModes" not in plist:
        plist = plist.replace(
            "</dict>\n</plist>",
            "    <key>UIBackgroundModes</key>\n    <array>\n        <string>remote-notification</string>\n    </array>\n</dict>\n</plist>",
            1,
        )
        info_plist.write_text(plist, encoding="utf-8")
        print(f"Added UIBackgroundModes remote-notification to {info_plist}")

widget_test = root / "test" / "widget_test.dart"
if widget_test.exists() and "MyApp" in widget_test.read_text(encoding="utf-8"):
    widget_test.unlink()
    print("Removed incompatible default test/widget_test.dart")
