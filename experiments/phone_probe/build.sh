#!/usr/bin/env bash
# Builds dist/TimeCraft_Phone_Test_<ver>.apk (debug-signed), after the unit tests.
set -euo pipefail
cd "$(dirname "$0")"
export JAVA_HOME="${JAVA_HOME:-$HOME/.local/opt/jdk-21}" ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
T=$(realpath -m ../../tmp/phone_probe)
./gradlew -q --project-cache-dir "$T/gradle" "-Pkotlin.project.persistent.dir=$T/kotlin" testDebugUnitTest assembleDebug
V=$(sed -n 's/.*versionName = "\(.*\)"/\1/p' build.gradle.kts)
cp "$T"/build/outputs/apk/debug/*.apk "../../dist/TimeCraft_Phone_Test_$V.apk"
ls -l "../../dist/TimeCraft_Phone_Test_$V.apk"
