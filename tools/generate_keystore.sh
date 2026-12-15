#!/usr/bin/env bash
# Tạo keystore ký ứng dụng (chạy MỘT LẦN, rồi sao lưu file .jks ở nơi an toàn).
# Cần JDK (lệnh keytool). Dùng: ./tools/generate_keystore.sh [file.jks] [alias]
set -euo pipefail

KEYSTORE="${1:-release.jks}"
ALIAS="${2:-weather}"

read -rsp "Đặt mật khẩu keystore (>= 6 ký tự): " PASS
echo

keytool -genkeypair -v \
  -keystore "$KEYSTORE" -alias "$ALIAS" \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=Weather App, O=Personal, C=VN"

echo
echo "===== Thêm 4 secrets vào GitHub (Settings > Secrets and variables > Actions) ====="
echo "KEYSTORE_PASSWORD = mật khẩu bạn vừa nhập"
echo "KEY_PASSWORD      = mật khẩu bạn vừa nhập (giống KEYSTORE_PASSWORD)"
echo "KEY_ALIAS         = $ALIAS"
echo "KEYSTORE_BASE64   = (chuỗi dài bên dưới)"
echo
base64 < "$KEYSTORE" | tr -d '\n'
echo
echo
echo "QUAN TRỌNG: sao lưu $KEYSTORE và mật khẩu. Mất khoá = không thể cập nhật app đã cài."
echo "Không commit file .jks lên Git (đã nằm trong .gitignore)."
