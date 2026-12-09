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

  echo "----------------------------------------"
  echo "در حال بررسی: $out_name ($repo)"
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
      echo "⚠ فایل $out_name حجمی معادل ${size_mb}MB دارد (بالای محدودیت گیت‌هاب) و نادیده گرفته شد."
      rm -f "$APK_DIR/$out_name.tmp"
    else
      mv "$APK_DIR/$out_name.tmp" "$APK_DIR/$out_name"
      echo "✓ $out_name (${size_mb}MB) با موفقیت ذخیره شد."
    fi
  else
    echo "✗ لینک مستقیم برای $out_name یافت نشد."
  fi
  sleep 1
}

# ۱. کلاینت‌های ضدسانسور، V2Ray، Sing-box، Clash و WARP
download_github_apk "2dust/v2rayNG" "v2rayNG_.*_arm64-v8a\.apk" "v2rayng.apk"
download_github_apk "hiddify/hiddify-app" "Android.*arm64-v8a.*\.apk|Hiddify-Android-universal\.apk" "hiddify.apk"
download_github_apk "MatsuriDayo/NekoBoxForAndroid" "arm64-v8a.*\.apk" "nekobox.apk"
download_github_apk "chen08209/FlClash" "arm64-v8a\.apk" "flclash.apk"
download_github_apk "MetaCubeX/ClashMetaForAndroid" "arm64-v8a.*\.apk" "clashmeta.apk"
download_github_apk "bepass-org/oblivion" "arm64-v8a.*\.apk|universal.*\.apk" "oblivion.apk"
download_github_apk "dovecote-mob/ByeDPIAndroid" "\.apk" "byedpi.apk"
download_github_apk "celzero/rethink-app" "arm64-v8a.*\.apk" "rethinkdns.apk"
download_github_apk "guardianproject/orbot-android" "arm64-v8a.*\.apk|universal.*\.apk" "orbot.apk"

# ۲. استورها و کلاینت‌های F-Droid
download_github_apk "Iamlooker/Droid-ify" "app-release\.apk" "droidify.apk"
download_github_apk "NeoApplications/Neo-Store" "Neo_Store_.*_release\.apk" "neostore.apk"
download_github_apk "ImranR98/Obtainium" "app-arm64-v8a-release\.apk" "obtainium.apk"

# ۳. ابزارهای انتقال فایل، دانلودر و رسانه
download_github_apk "localsend/localsend" "android-arm64v8a\.apk" "localsend.apk"
download_github_apk "JunkFood02/Seal" "arm64-v8a-release\.apk" "seal.apk"
download_github_apk "TeamNewPipe/NewPipe" "NewPipe_v.*\.apk" "newpipe.apk"
download_github_apk "BobbyESP/Spowlo" "arm64-v8a.*\.apk" "spowlo.apk"

# ۴. امنیت، احراز هویت و ابزارهای کاربردی روزمره
download_github_apk "beemdevelopment/Aegis" "aegis-.*\.apk" "aegis.apk"
download_github_apk "kunzisoft/KeePassDX" "KeePassDX-.*-libre\.apk" "keepassdx.apk"
download_github_apk "TachibanaGeneralLaboratories/download-navi" "DownloadNavi-.*\.apk" "downloadnavi.apk"
download_github_apk "KDE/kdeconnect-android" "kdeconnect-android-.*\.apk" "kdeconnect.apk"

echo "----------------------------------------"
echo "در حال ساخت و امضای ایندکس F-Droid..."
fdroid update --create-metadata

echo "در حال ثبت نام و توضیحات فارسی برای برنامه‌ها..."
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

echo "----------------------------------------"
echo "در حال آپلود تمام برنامه‌ها به گیت‌هاب..."
git add .
git commit -m "Bulk add 20 essential apps with Persian metadata" || echo "تغییر جدیدی برای ثبت وجود ندارد."
git push
echo "عملیات به پایان رسید!"
