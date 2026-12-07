#!/bin/bash
set -x
PKG=com.maktabi.office2
mkdir -p shots
adb shell getprop ro.product.cpu.abilist
adb install -r -g app.apk || { echo INSTALL_FAILED; exit 0; }
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $PKG
adb logcat -c
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1; sleep 15; adb exec-out screencap -p > shots/0-home.png
for f in a.docx b.xlsx c.pptx; do adb push smoke/$f /sdcard/Download/$f; done
adb shell am force-stop $PKG
open() { adb shell am start -W -a android.intent.action.VIEW -d "file:///sdcard/Download/$1" -t "$2" $PKG; sleep 40; adb exec-out screencap -p > shots/$3.png; adb shell am force-stop $PKG; }
adb shell appops set $PKG MANAGE_EXTERNAL_STORAGE allow
open a.docx application/vnd.openxmlformats-officedocument.wordprocessingml.document 1-doc
open b.xlsx application/vnd.openxmlformats-officedocument.spreadsheetml.sheet 2-sheet
open c.pptx application/vnd.openxmlformats-officedocument.presentationml.presentation 3-slides
echo "===== CRASHES ====="
adb logcat -d -b crash | head -80
adb logcat -d | grep -iE "FATAL|AndroidRuntime|libc.*Fatal|$PKG" | head -60
echo "===== END ====="
