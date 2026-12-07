#!/usr/bin/env bash
# Tạo hoặc đổi mật khẩu tài khoản quản trị. Mật khẩu nhập ở đây, không ghi vào file nào.
set -e
cd "$(dirname "$0")"
export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk-amd64}
JAR=$(ls target/anhstarot-*.jar 2>/dev/null | head -1)
[ -z "$JAR" ] && { echo "Chưa build. Chạy ./run-dev.sh trước."; exit 1; }
read -rp "Tên đăng nhập: " U
read -rsp "Mật khẩu (tối thiểu 10 ký tự): " P; echo
read -rsp "Nhập lại mật khẩu: " P2; echo
[ "$P" != "$P2" ] && { echo "Hai mật khẩu không khớp."; exit 1; }
ADMIN_PASSWORD="$P" "$JAVA_HOME/bin/java" -jar "$JAR" --spring.main.web-application-type=none --logging.level.root=WARN --admin.create="$U" ${ADMIN_EMAIL:+--admin.email="$ADMIN_EMAIL"}
