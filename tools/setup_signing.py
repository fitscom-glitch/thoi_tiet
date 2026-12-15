#!/usr/bin/env python3
"""Vá android/app/build.gradle(.kts) do `flutter create` sinh ra để ký release
bằng android/key.properties. Không có key.properties thì vẫn dùng khoá debug
(để `flutter run` local hoạt động). Chạy nhiều lần vẫn an toàn."""
import pathlib
import re
import sys

APP = pathlib.Path(__file__).resolve().parent.parent / "android" / "app"

# Trong .kts, `java` trỏ tới extension của Gradle nên phải import ở đầu file.
KTS_IMPORTS = '''import java.io.FileInputStream
import java.util.Properties

'''
KTS_LOAD = '''val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

'''
KTS_SIGNING = '''    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

'''
KTS_USE = 'signingConfig = if (hasReleaseKey) signingConfigs.getByName("release") else signingConfigs.getByName("debug")'

GROOVY_LOAD = '''def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
def hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

'''
GROOVY_SIGNING = '''    signingConfigs {
        if (hasReleaseKey) {
            release {
                keyAlias keystoreProperties['keyAlias']
                keyPassword keystoreProperties['keyPassword']
                storeFile file(keystoreProperties['storeFile'])
                storePassword keystoreProperties['storePassword']
            }
        }
    }

'''
GROOVY_USE = 'signingConfig = hasReleaseKey ? signingConfigs.release : signingConfigs.debug'


def fail(msg):
    print(f"::error::setup_signing: {msg}")
    sys.exit(1)


def patch(path, load, signing, use, imports=""):
    s = path.read_text(encoding="utf-8")
    if "hasReleaseKey" in s:
        print(f"{path.name}: đã được vá trước đó")
        return
    m = re.search(r"^android\s*\{", s, re.M)
    if not m:
        fail(f"không thấy khối android {{}} trong {path.name}")
    s = s[: m.start()] + load + s[m.start():]
    m = re.search(r"^[ \t]*buildTypes\s*\{", s, re.M)
    if not m:
        fail(f"không thấy khối buildTypes trong {path.name}")
    s = s[: m.start()] + signing + s[m.start():]
    pattern = re.compile(r'signingConfig\s*=?\s*signingConfigs(?:\.getByName\("debug"\)|\.debug)')
    s, n = pattern.subn(lambda _: use, s)
    if n == 0:
        fail(f"không thấy dòng signingConfig debug trong {path.name}")
    path.write_text(imports + s, encoding="utf-8")
    print(f"{path.name}: đã vá ký release")


kts, groovy = APP / "build.gradle.kts", APP / "build.gradle"
if kts.exists():
    patch(kts, KTS_LOAD, KTS_SIGNING, KTS_USE, KTS_IMPORTS)
elif groovy.exists():
    patch(groovy, GROOVY_LOAD, GROOVY_SIGNING, GROOVY_USE)
else:
    fail("không tìm thấy android/app/build.gradle(.kts)")
