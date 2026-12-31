#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

# Runs PopSeat on Android, preferring a USB-connected phone over an
# emulator. Starts an emulator when nothing is connected. Extra arguments are
# passed to flutter, e.g. `scripts/run-android.sh --profile`.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
ADB="$ANDROID_HOME/platform-tools/adb"

"$ADB" start-server >/dev/null
mapfile -t ready < <("$ADB" devices | awk 'NR>1 && $2=="device" {print $1}')

serial="${ready[0]:-}"
for s in "${ready[@]}"; do
    [[ "$s" != emulator-* ]] && { serial="$s"; break; }
done

if [[ -z "$serial" ]]; then
    scripts/start_emulator.sh
    serial="emulator-5554"
fi

echo "Using device: $serial"
exec flutter run --device-id "$serial" "$@"
