#!/bin/bash
set -e

mkdir -p www
cp chart_converter.html www/index.html

npm init -y
npm install @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/filesystem@6
npx cap init "FNF Chart Converter" "com.fnf.chartconverter" --web-dir="www"
npx cap add android

# บังคับใช้ pack.png เป็นไอคอนแอปทุกขนาดหน้าจอ และลบ Adaptive Icon เริ่มต้นออก
if [ -f "pack.png" ]; then
  rm -rf android/app/src/main/res/mipmap-anydpi-v26
  for dir in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
    mkdir -p android/app/src/main/res/$dir
    cp pack.png android/app/src/main/res/$dir/ic_launcher.png
    cp pack.png android/app/src/main/res/$dir/ic_launcher_round.png
    cp pack.png android/app/src/main/res/$dir/ic_launcher_foreground.png
  done
fi

sed -i 's/minSdkVersion = .*/minSdkVersion = 24/g' android/variables.gradle
sed -i 's/targetSdkVersion = .*/targetSdkVersion = 34/g' android/variables.gradle

npx cap sync android

cd android
chmod +x gradlew
./gradlew assembleDebug --stacktrace
