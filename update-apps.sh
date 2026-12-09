#!/bin/bash
set -e

REPO_DIR="$HOME/my-fdroid-repo"
APK_DIR="$REPO_DIR/repo"
export ANDROID_HOME=/usr/lib/android-sdk

mkdir -p "$APK_DIR"
cd "$REPO_DIR"

download_github_apk() {
  local repo="$1"
  local pattern="$2"
  local out_name="$3"

  echo "در حال بررسی آخرین نسخه $out_name از $repo ..."
  local url
  url=$(curl -s "https://api.github.com/repos/${repo}/releases/latest" \
    | grep "browser_download_url" \
    | grep -E "$pattern" \
    | head -n 1 \
    | cut -d '"' -f 4)

  if [ -n "$url" ]; then
    echo "در حال دانلود: $url"
    curl -L --fail -o "$APK_DIR/$out_name" "$url"
    echo "$out_name با موفقیت دانلود شد."
  else
    echo "لینک دانلود برای $out_name پیدا نشد (خطا یا محدودیت API)."
  fi
}

# دانلود آخرین نسخه برنامه‌های کاربردی و ضدسانسور
download_github_apk "hiddify/hiddify-app" "Android.*arm64-v8a.*\.apk|Hiddify-Android-universal\.apk" "hiddify.apk"
download_github_apk "MatsuriDayo/NekoBoxForAndroid" "arm64-v8a.*\.apk" "nekobox.apk"
download_github_apk "Iamlooker/Droid-ify" "app-release\.apk" "droidify.apk"
download_github_apk "localsend/localsend" "android-arm64v8a\.apk" "localsend.apk"
download_github_apk "JunkFood02/Seal" "arm64-v8a-release\.apk" "seal.apk"

echo "در حال بازسازی ایندکس F-Droid..."
fdroid update --create-metadata

echo "در حال آپلود به مخزن گیت‌هاب..."
git add .
git commit -m "Auto-update and add recommended apps" || echo "تغییر جدیدی برای ثبت وجود ندارد."
git push

echo "عملیات با موفقیت به پایان رسید!"
