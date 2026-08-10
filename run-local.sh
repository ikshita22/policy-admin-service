#!/usr/bin/env bash
# run-local.sh — downloads portable JDK 17 and Maven to .localjdk and .localmaven and runs the Spring Boot app
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
JDK_DIR="$ROOT_DIR/.localjdk"
MAVEN_DIR="$ROOT_DIR/.localmaven"
mkdir -p "$JDK_DIR" "$MAVEN_DIR"

if command -v java >/dev/null && command -v mvn >/dev/null; then
  echo "Found system java and mvn — using them"
  mvn -Dspring-boot.run.profiles=default -Dspring-boot.run.jvmArguments='-Dspring.h2.console.enabled=true' spring-boot:run
  exit 0
fi

if ! command -v java >/dev/null; then
  echo "Downloading Temurin JDK 17 (x64)..."
  JDK_URL="https://github.com/adoptium/temurin17-binaries/releases/latest/download/OpenJDK17U-jdk_x64_linux_hotspot.tar.gz"
  curl -L "$JDK_URL" -o /tmp/jdk.tar.gz
  tar -xzf /tmp/jdk.tar.gz -C "$JDK_DIR" --strip-components=1
  rm /tmp/jdk.tar.gz
  export PATH="$JDK_DIR/bin:$PATH"
fi

if ! command -v mvn >/dev/null; then
  echo "Downloading Apache Maven..."
  MVN_URL="https://dlcdn.apache.org/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.tar.gz"
  curl -L "$MVN_URL" -o /tmp/mvn.tar.gz
  tar -xzf /tmp/mvn.tar.gz -C "$MAVEN_DIR" --strip-components=1
  rm /tmp/mvn.tar.gz
  export PATH="$MAVEN_DIR/bin:$PATH"
fi

mvn -Dspring-boot.run.profiles=default -Dspring-boot.run.jvmArguments='-Dspring.h2.console.enabled=true' spring-boot:run
