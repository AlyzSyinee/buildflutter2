#!/usr/bin/env bash
set -euo pipefail

# UCHIHA NIGHT Android build engine
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

MODE="${1:-release}"
case "$MODE" in
  release|debug) ;;
  *)
    echo "Usage: ./scripts/build_android.sh [release|debug]"
    exit 2
    ;;
esac

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter SDK tidak ditemukan. Install Flutter dan tambahkan ke PATH."
  exit 1
fi

if ! command -v java >/dev/null 2>&1; then
  echo "ERROR: Java tidak ditemukan. Install JDK 17."
  exit 1
fi

JAVA_VERSION="$(java -version 2>&1 | head -n 1)"
echo "Java terdeteksi: $JAVA_VERSION"
echo "Flutter:"
flutter --version

# Generate missing Android platform files/wrapper without replacing Dart source.
flutter create --platforms=android --org com.uchiha .

# Preserve/verify the app identity expected by this project.
if ! grep -q 'namespace = "com.uchiha.night"' android/app/build.gradle.kts; then
  echo 'ERROR: namespace Android bukan com.uchiha.night.'
  exit 1
fi
if ! grep -q 'applicationId = "com.uchiha.night"' android/app/build.gradle.kts; then
  echo 'ERROR: applicationId Android bukan com.uchiha.night.'
  exit 1
fi

flutter pub get

if [ "$MODE" = "release" ]; then
  flutter build apk --release
  OUTPUT="build/app/outputs/flutter-apk/app-release.apk"
else
  flutter build apk --debug
  OUTPUT="build/app/outputs/flutter-apk/app-debug.apk"
fi

if [ ! -f "$OUTPUT" ]; then
  echo "ERROR: Build selesai tetapi APK tidak ditemukan: $OUTPUT"
  exit 1
fi

echo
echo "BUILD BERHASIL"
echo "APK: $ROOT/$OUTPUT"
