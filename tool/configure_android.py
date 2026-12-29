#!/usr/bin/env python3
"""
Configures generated Android Gradle & Manifest files inside mobile_flutter/
for firebase_core, firebase_messaging, and flutter_local_notifications.
Supports both Kotlin DSL (build.gradle.kts) and Groovy (build.gradle).
"""
from pathlib import Path
import re

root = Path.cwd()
app_dir = root / "android" / "app"
kts_file = app_dir / "build.gradle.kts"
groovy_file = app_dir / "build.gradle"
manifest_file = app_dir / "src" / "main" / "AndroidManifest.xml"
google_services = app_dir / "google-services.json"


def patch_kts(path: Path) -> None:
    text = path.read_text(encoding="utf-8")

    # Ensure compileSdk 36 for modern AndroidX / Firebase / notification AAR metadata
    text = re.sub(
        r"compileSdk\s*=\s*[^\r\n]+",
        "compileSdk = 36",
        text,
        count=1,
    )

    # Ensure minSdk 23 for firebase_core / firebase_messaging
    text = re.sub(
        r"minSdk\s*=\s*[^\r\n]+",
        "minSdk = 23",
        text,
        count=1,
    )

    # Ensure multiDexEnabled = true in defaultConfig
    if "multiDexEnabled" not in text:
        text = re.sub(
            r"(defaultConfig\s*\{)",
            r"\1\n        multiDexEnabled = true",
            text,
            count=1,
        )

    # Enable core library desugaring in compileOptions
    if "isCoreLibraryDesugaringEnabled" not in text:
        if "compileOptions" in text:
            text = re.sub(
                r"(compileOptions\s*\{)",
                r"\1\n        isCoreLibraryDesugaringEnabled = true",
                text,
                count=1,
            )
        else:
            text = re.sub(
                r"(android\s*\{)",
                r"\1\n    compileOptions {\n        isCoreLibraryDesugaringEnabled = true\n        sourceCompatibility = JavaVersion.VERSION_17\n        targetCompatibility = JavaVersion.VERSION_17\n    }",
                text,
                count=1,
            )

    # Add desugar_jdk_libs dependency
    if "desugar_jdk_libs" not in text:
        if re.search(r"(?m)^dependencies\s*\{", text):
            text = re.sub(
                r"(?m)(^dependencies\s*\{)",
                r'\1\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")',
                text,
                count=1,
            )
        else:
            text += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n}\n'

    # Apply Google Services plugin only if google-services.json was restored
    if google_services.exists() and "com.google.gms.google-services" not in text:
        settings_kts = root / "android" / "settings.gradle.kts"
        if settings_kts.exists():
            st = settings_kts.read_text(encoding="utf-8")
            if "com.google.gms.google-services" not in st:
                st = re.sub(
                    r"(plugins\s*\{)",
                    r'\1\n    id("com.google.gms.google-services") version "4.4.2" apply false',
                    st,
                    count=1,
                )
                settings_kts.write_text(st, encoding="utf-8")
        text = re.sub(
            r"(plugins\s*\{)",
            r'\1\n    id("com.google.gms.google-services")',
            text,
            count=1,
        )

    path.write_text(text, encoding="utf-8")
    print(f"Patched Kotlin DSL Gradle file: {path}")


def patch_groovy(path: Path) -> None:
    text = path.read_text(encoding="utf-8")

    text = re.sub(
        r"compileSdkVersion\s+[^\r\n]+|compileSdk\s*=?\s*[^\r\n]+",
        "compileSdk 36",
        text,
        count=1,
    )
    text = re.sub(
        r"minSdkVersion\s+[^\r\n]+|minSdk\s*=?\s*[^\r\n]+",
        "minSdk 23",
        text,
        count=1,
    )

    if "multiDexEnabled" not in text:
        text = re.sub(
            r"(defaultConfig\s*\{)",
            r"\1\n        multiDexEnabled true",
            text,
            count=1,
        )

    if "coreLibraryDesugaringEnabled" not in text:
        if "compileOptions" in text:
            text = re.sub(
                r"(compileOptions\s*\{)",
                r"\1\n        coreLibraryDesugaringEnabled true",
                text,
                count=1,
            )
        else:
            text = re.sub(
                r"(android\s*\{)",
                r"\1\n    compileOptions {\n        coreLibraryDesugaringEnabled true\n        sourceCompatibility JavaVersion.VERSION_17\n        targetCompatibility JavaVersion.VERSION_17\n    }",
                text,
                count=1,
            )

    if "desugar_jdk_libs" not in text:
        if re.search(r"(?m)^dependencies\s*\{", text):
            text = re.sub(
                r"(?m)(^dependencies\s*\{)",
                r"\1\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'",
                text,
                count=1,
            )
        else:
            text += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'\n}\n"

    if google_services.exists() and "com.google.gms.google-services" not in text:
        settings_groovy = root / "android" / "settings.gradle"
        if settings_groovy.exists():
            st = settings_groovy.read_text(encoding="utf-8")
            if "com.google.gms.google-services" not in st:
                st = re.sub(
                    r"(plugins\s*\{)",
                    r'\1\n    id "com.google.gms.google-services" version "4.4.2" apply false',
                    st,
                    count=1,
                )
                settings_groovy.write_text(st, encoding="utf-8")
        text = re.sub(
            r"(plugins\s*\{)",
            r'\1\n    id "com.google.gms.google-services"',
            text,
            count=1,
        )

    path.write_text(text, encoding="utf-8")
    print(f"Patched Groovy Gradle file: {path}")


def patch_manifest(path: Path) -> None:
    if not path.exists():
        return
    text = path.read_text(encoding="utf-8")
    perms = [
        '<uses-permission android:name="android.permission.INTERNET"/>',
        '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
    ]
    missing = [p for p in perms if p.split('"')[1] not in text]
    if missing:
        inject = "\n    ".join(missing)
        text = text.replace(
            "<application",
            f"    {inject}\n    <application",
            1,
        )
        path.write_text(text, encoding="utf-8")
        print(f"Patched AndroidManifest permissions: {path}")


TARGET_GRADLE_VERSION = ""
TARGET_AGP_VERSION = ""
TARGET_KOTLIN_VERSION = ""


def patch_wrapper_and_settings() -> None:
    if TARGET_GRADLE_VERSION:
        wp = root / "android" / "gradle" / "wrapper" / "gradle-wrapper.properties"
        if wp.exists():
            wt = wp.read_text(encoding="utf-8")
            wt_new = re.sub(
                r"gradle-[0-9.]+-(all|bin)\.zip",
                rf"gradle-{TARGET_GRADLE_VERSION}-\1.zip",
                wt,
            )
            if wt_new != wt:
                wp.write_text(wt_new, encoding="utf-8")
                print(f"Updated Gradle wrapper version to {TARGET_GRADLE_VERSION}")

    if TARGET_AGP_VERSION or TARGET_KOTLIN_VERSION:
        for fname in ("settings.gradle.kts", "settings.gradle"):
            sp = root / "android" / fname
            if not sp.exists():
                continue
            st = sp.read_text(encoding="utf-8")
            st_new = st
            if TARGET_AGP_VERSION:
                st_new = re.sub(
                    r'(id\(["\']com\.android\.application["\']\)\s+version\s+["\'])[^"\']+(["\'])',
                    rf"\g<1>{TARGET_AGP_VERSION}\2",
                    st_new,
                )
            if TARGET_KOTLIN_VERSION:
                st_new = re.sub(
                    r'(id\(["\']org\.jetbrains\.kotlin\.android["\']\)\s+version\s+["\'])[^"\']+(["\'])',
                    rf"\g<1>{TARGET_KOTLIN_VERSION}\2",
                    st_new,
                )
            if st_new != st:
                sp.write_text(st_new, encoding="utf-8")
                print(f"Updated AGP/Kotlin versions in {sp}")


if kts_file.exists():
    patch_kts(kts_file)
elif groovy_file.exists():
    patch_groovy(groovy_file)
else:
    raise SystemExit("Neither android/app/build.gradle.kts nor android/app/build.gradle was found!")

patch_manifest(manifest_file)
patch_wrapper_and_settings()

# Clean default flutter_create widget_test.dart if it references MyApp
widget_test = root / "test" / "widget_test.dart"
if widget_test.exists() and "MyApp" in widget_test.read_text(encoding="utf-8"):
    widget_test.unlink()
    print("Removed incompatible default test/widget_test.dart")
