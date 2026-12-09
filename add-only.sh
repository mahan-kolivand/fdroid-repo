#!/bin/bash
set -e

REPO_DIR="$HOME/my-fdroid-repo"
APK_DIR="$REPO_DIR/repo"
export ANDROID_HOME=/usr/lib/android-sdk

mkdir -p "$APK_DIR"
cd "$REPO_DIR"

add_if_missing() {
  local repo="$1"
  local pattern="$2"
  local out_name="$3"

  # اگر فایل از قبل وجود دارد، رد شو و آپدیت نکن
  if [ -f "$APK_DIR/$out_name" ]; then
    echo "⏭ $out_name از قبل موجود است (رد شد)."
    return
  fi

  echo "📥 در حال دریافت برنامه جدید: $out_name ($repo)"
  local url
  url=$(curl -s "https://api.github.com/repos/${repo}/releases/latest" \
    | grep "browser_download_url" \
    | grep -E "$pattern" \
    | head -n 1 \
    | cut -d '"' -f 4)

  if [ -n "$url" ]; then
    curl -L --fail -s -o "$APK_DIR/$out_name.tmp" "$url" || { echo "✗ خطا در دانلود $out_name"; rm -f "$APK_DIR/$out_name.tmp"; return; }
    local size_mb
    size_mb=$(du -m "$APK_DIR/$out_name.tmp" | cut -f1)
    if [ "$size_mb" -ge 95 ]; then
      echo "⚠ فایل $out_name حجمی معادل ${size_mb}MB دارد (بالای محدودیت ۹۵ مگابایت گیت‌هاب) و اضافه نشد."
      rm -f "$APK_DIR/$out_name.tmp"
    else
      mv "$APK_DIR/$out_name.tmp" "$APK_DIR/$out_name"
      echo "✓ $out_name (${size_mb}MB) اضافه شد."
    fi
  else
    echo "✗ لینک دانلود برای $out_name پیدا نشد."
  fi
  sleep 1
}

# لیست برنامه‌های جدید برای اضافه کردن (هر موردی که از قبل باشد نادیده گرفته می‌شود)
add_if_missing "2dust/v2rayNG" "v2rayNG_.*_arm64-v8a\.apk" "v2rayng.apk"
add_if_missing "hiddify/hiddify-app" "Android.*arm64-v8a.*\.apk|Hiddify-Android-universal\.apk" "hiddify.apk"
add_if_missing "MatsuriDayo/NekoBoxForAndroid" "arm64-v8a.*\.apk" "nekobox.apk"
add_if_missing "chen08209/FlClash" "arm64-v8a\.apk" "flclash.apk"
add_if_missing "MetaCubeX/ClashMetaForAndroid" "arm64-v8a.*\.apk" "clashmeta.apk"
add_if_missing "bepass-org/oblivion" "arm64-v8a.*\.apk|universal.*\.apk" "oblivion.apk"
add_if_missing "dovecote-mob/ByeDPIAndroid" "\.apk" "byedpi.apk"
add_if_missing "celzero/rethink-app" "arm64-v8a.*\.apk" "rethinkdns.apk"
add_if_missing "guardianproject/orbot-android" "arm64-v8a.*\.apk|universal.*\.apk" "orbot.apk"
add_if_missing "Iamlooker/Droid-ify" "app-release\.apk" "droidify.apk"
add_if_missing "NeoApplications/Neo-Store" "Neo_Store_.*_release\.apk" "neostore.apk"
add_if_missing "ImranR98/Obtainium" "app-arm64-v8a-release\.apk" "obtainium.apk"
add_if_missing "localsend/localsend" "android-arm64v8a\.apk" "localsend.apk"
add_if_missing "JunkFood02/Seal" "arm64-v8a-release\.apk" "seal.apk"
add_if_missing "TeamNewPipe/NewPipe" "NewPipe_v.*\.apk" "newpipe.apk"
add_if_missing "BobbyESP/Spowlo" "arm64-v8a.*\.apk" "spowlo.apk"
add_if_missing "beemdevelopment/Aegis" "aegis-.*\.apk" "aegis.apk"
add_if_missing "kunzisoft/KeePassDX" "KeePassDX-.*-libre\.apk" "keepassdx.apk"
add_if_missing "TachibanaGeneralLaboratories/download-navi" "DownloadNavi-.*\.apk" "downloadnavi.apk"
add_if_missing "KDE/kdeconnect-android" "kdeconnect-android-.*\.apk" "kdeconnect.apk"

echo "----------------------------------------"
echo "در حال ثبت برنامه‌های جدید در ایندکس..."
fdroid update --create-metadata

python3 -c '
import json
path = "repo/index-v2.json"
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

custom_meta = {
    "v2rayng": ("v2rayNG", "محبوب‌ترین کلاینت متن‌باز Xray و V2Ray برای اندروید با پشتیبانی از پروتکل‌های جدید", "2dust"),
    "hiddify": ("هیدیفای (Hiddify)", "کلاینت قدرتمند مبتنی بر Sing-box با پشتیبانی از Reality، Fragment و رابط کاربری فارسی", "Hiddify"),
    "nekobox": ("نکوباکس (NekoBox)", "کلاینت حرفه‌ای و سبک V2Ray و Sing-box برای مدیریت پیشرفته کانفیگ‌ها", "MatsuriDayo"),
    "flclash": ("اف‌ال کلش (FlClash)", "کلاینت مدرن و گرافیکی مبتنی بر هسته Clash Meta با قوانین مسیریابی هوشمند", "chen08209"),
    "metacubex": ("کلش متا (Clash Meta)", "کلاینت رسمی و پرسرعت Mihomo برای اجرای اشتراک‌های هوشمند Clash", "MetaCubeX"),
    "oblivion": ("اوبلیویون (Oblivion)", "کلاینت بهینه‌سازی‌شده Cloudflare WARP برای اتصال سریع و عبور از اختلالات شبکه", "Bepass"),
    "byedpi": ("بای‌دی‌پی‌آی (ByeDPI)", "ابزار تغییر بسته‌های شبکه (DPI Bypass) برای باز کردن سایت‌ها بدون نیاز به سرور خارجی", "dovecote-mob"),
    "rethink": ("ریتینک دی‌ان‌اس (RethinkDNS)", "فایروال پیشرفته، رمزنگاری DNS و کلاینت WireGuard در یک برنامه متن‌باز", "Celzero"),
    "orbot": ("اوربات (Orbot)", "ابزار رسمی اتصال کل ترافیک گوشی به شبکه امن و ناشناس Tor", "Guardian Project"),
    "droidify": ("درویدیفای (Droid-ify)", "کلاینت مدرن، سریع و متریال برای اتصال به مخزن F-Droid و دریافت خودکار آپدیت‌ها", "Iamlooker"),
    "neostore": ("نئو استور (Neo Store)", "رابط کاربری پیشرفته و پرسرعت برای مدیریت مخازن F-Droid", "NeoApplications"),
    "obtainium": ("ابتینیوم (Obtainium)", "دریافت مستقیم آپدیت برنامه‌ها از گیت‌هاب و منابع اصلی بدون نیاز به استور واسط", "ImranR98"),
    "localsend": ("لوکال‌سند (LocalSend)", "انتقال فوق‌سریع فایل بین اندروید، ویندوز، لینوکس و آیفون از طریق وای‌فای محلی", "Tien Do Nam"),
    "seal": ("سیل (Seal)", "دانلودر متن‌باز ویدیو و موزیک از یوتیوب، اینستاگرام، توییتر و ساندکلاد", "JunkFood02"),
    "newpipe": ("نیوپایپ (NewPipe)", "کلاینت سبک و بدون تبلیغ یوتیوب با امکان پخش در پس‌زمینه و دانلود ویدیو", "TeamNewPipe"),
    "spowlo": ("اسپولو (Spowlo)", "دانلود موزیک و پلی‌لیست‌های اسپاتیفای با کیفیت بالا و کاور اصلی", "BobbyESP"),
    "aegis": ("ایجیس (Aegis Authenticator)", "برنامه امن و متن‌باز احراز هویت دومرحله‌ای با قابلیت رمزنگاری و بکاپ‌گیری", "Beem Development"),
    "keepassdx": ("کی‌پس (KeePassDX)", "مدیر رمز عبور آفلاین و فوق‌امن برای نگهداری تمام پسوردها و کلیدها", "Kunzisoft"),
    "downloadnavi": ("دانلود ناوی (Download Navi)", "مدیریت دانلود حرفه‌ای و متن‌باز اندروید برای دانلود فایل‌های حجیم", "Tachibana"),
    "kdeconnect": ("کی‌دی‌ای کانکت (KDE Connect)", "اتصال یکپارچه گوشی اندروید به کامپیوتر لینوکس و ویندوز برای انتقال فایل و کلیپ‌بورد", "KDE Community")
}

for pkg_id, pkg in data.get("packages", {}).items():
    low = pkg_id.lower()
    for key, (fa_name, fa_desc, author) in custom_meta.items():
        if key in low:
            pkg.setdefault("metadata", {})
            pkg["metadata"]["name"] = {"fa-IR": fa_name, "en-US": fa_name}
            pkg["metadata"]["summary"] = {"fa-IR": fa_desc}
            pkg["metadata"]["authorName"] = author

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
'

git add .
git commit -m "Add new apps to repository" || echo "برنامه جدیدی برای ثبت وجود نداشت."
git push
echo "پایان!"
