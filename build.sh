#!/bin/bash
set -e

mkdir -p www
cp chart_converter.html www/index.html

npm init -y
npm install @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/filesystem@6
npx cap init "FNF Chart Converter" "com.fnf.chartconverter" --web-dir="www"
npx cap add android

if [ -f "pack.png" ]; then
  mkdir -p android/app/src/main/res/mipmap-xxxhdpi
  cp pack.png android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png
  cp pack.png android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png
fi

sed -i 's/minSdkVersion = .*/minSdkVersion = 24/g' android/variables.gradle
sed -i 's/targetSdkVersion = .*/targetSdkVersion = 34/g' android/variables.gradle

npx cap sync android

cd android
chmod +x gradlew
./gradlew assembleDebug --stacktrace
