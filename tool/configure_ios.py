#!/usr/bin/env python3
"""
Configures generated iOS Podfile, Xcode project deployment target, and Info.plist
inside mobile_flutter/ for firebase_core, firebase_messaging, and flutter_local_notifications.
"""
from pathlib import Path
import re

root = Path.cwd()
ios_dir = root / "ios"
podfile = ios_dir / "Podfile"
pbxproj = ios_dir / "Runner.xcodeproj" / "project.pbxproj"
info_plist = ios_dir / "Runner" / "Info.plist"

DEFAULT_PODFILE = """platform :ios, '14.0'

ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first"
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try deleting Generated.xcconfig, then run flutter pub get"
end

require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
  target 'RunnerTests' do
    inherit! :search_paths
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '14.0'
      config.build_settings['CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES'] = 'YES'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
"""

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

    if "IPHONEOS_DEPLOYMENT_TARGET" not in text and "flutter_additional_ios_build_settings(target)" in text:
        text = text.replace(
            "flutter_additional_ios_build_settings(target)",
            "flutter_additional_ios_build_settings(target)\n"
            "    target.build_configurations.each do |config|\n"
            "      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '14.0'\n"
            "      config.build_settings['CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES'] = 'YES'\n"
            "    end",
            1,
        )
    podfile.write_text(text, encoding="utf-8")
    print(f"Patched existing iOS Podfile deployment target to 14.0: {podfile}")
elif ios_dir.exists():
    podfile.write_text(DEFAULT_PODFILE, encoding="utf-8")
    print(f"Generated configured iOS Podfile (iOS 14.0 + Firebase modular headers): {podfile}")

if pbxproj.exists():
    pbx = pbxproj.read_text(encoding="utf-8")
    updated_pbx = re.sub(
        r"IPHONEOS_DEPLOYMENT_TARGET\s*=\s*[0-9.]+;",
        "IPHONEOS_DEPLOYMENT_TARGET = 14.0;",
        pbx,
    )
    if updated_pbx != pbx:
        pbxproj.write_text(updated_pbx, encoding="utf-8")
        print(f"Updated Xcode project IPHONEOS_DEPLOYMENT_TARGET to 14.0: {pbxproj}")

if info_plist.exists():
    plist = info_plist.read_text(encoding="utf-8")
    if "UIBackgroundModes" not in plist:
        plist = plist.replace(
            "</dict>\n</plist>",
            "    <key>UIBackgroundModes</key>\n    <array>\n        <string>remote-notification</string>\n    </array>\n</dict>\n</plist>",
            1,
        )
    if "ITSAppUsesNonExemptEncryption" not in plist:
        plist = plist.replace(
            "</dict>\n</plist>",
            "    <key>ITSAppUsesNonExemptEncryption</key>\n    <false/>\n</dict>\n</plist>",
            1,
        )
    info_plist.write_text(plist, encoding="utf-8")
    print(f"Configured Info.plist: {info_plist}")

widget_test = root / "test" / "widget_test.dart"
if widget_test.exists() and "MyApp" in widget_test.read_text(encoding="utf-8"):
    widget_test.unlink()
    print("Removed incompatible default test/widget_test.dart")
