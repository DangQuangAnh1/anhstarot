#!/usr/bin/env bash
# Build lại và khởi động app ở cổng 8090 (dev). Log ghi ra app.log.
set -e
cd "$(dirname "$0")"
export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk-amd64}
MVN=${MVN:-$(command -v mvn || echo "$HOME/.m2/wrapper/dists/apache-maven-3.10.0/dae9a06d/bin/mvn")}
pkill -f 'anhstarot-0.1.0-SNAPSHOT.jar' || true
"$MVN" -q -o -DskipTests package
nohup "$JAVA_HOME/bin/java" -jar target/anhstarot-0.1.0-SNAPSHOT.jar > app.log 2>&1 &
for _ in $(seq 1 60); do
  curl -s -o /dev/null -w '%{http_code}' localhost:8090/ 2>/dev/null | grep -q 200 && { echo "started"; exit 0; }
  sleep 1
done
echo "không khởi động được, xem app.log"; exit 1
