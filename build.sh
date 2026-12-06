#!/bin/bash
set -e

mkdir -p www
cp chart_converter.html www/index.html

npm init -y
npm install @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/filesystem@6
npx cap init "FNF Chart Converter" "com.fnf.chartconverter" --web-dir="www"
npx cap add android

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

# ตรวจสอบไฟล์ลายเซ็น (Keystore) ถ้ายังไม่มีให้สร้างใหม่ ถ้ามีแล้วให้ใช้ของเดิม
if [ ! -f "my-release-key.jks" ]; then
  keytool -genkey -v -keystore my-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias fnfkey -storepass 123456 -keypass 123456 -dname "CN=FNFConverter, OU=Mod, O=FNF, L=TH, S=TH, C=TH"
fi

# บังคับให้ทั้ง Debug และ Release ใช้ลายเซ็นจาก my-release-key.jks ตัวเดียวกันเสมอ
cp my-release-key.jks android/app/my-release-key.jks

cat << 'EOF' >> android/app/build.gradle

android {
    signingConfigs {
        customSign {
            storeFile file("my-release-key.jks")
            storePassword "123456"
            keyAlias "fnfkey"
            keyPassword "123456"
        }
    }
    buildTypes {
        debug {
            signingConfig signingConfigs.customSign
        }
        release {
            signingConfig signingConfigs.customSign
        }
    }
}
EOF

cd android
chmod +x gradlew
./gradlew assembleDebug --stacktrace
