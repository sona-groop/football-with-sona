#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Carol and Josh (jhdrummer3).
# Uncompress the recorded voices of an installed copy:  unpack-voices.sh FOLDER
# Each .flac becomes a 24-bit, 48,000 Hz, stereo .wav with exactly the same sound. The app plays the
# .wav when there is one, else the .flac, so without the flac program everything still works.
set -euo pipefail
dir=$1
command -v flac >/dev/null || { echo "Note: the voices stay packed, because the flac program is missing. They sound the same."; exit 0; }
find "$dir" -name '*.flac' -print0 | xargs -0 -r -n 40 -P "${NIX_BUILD_CORES:-4}" flac --decode --silent --force --delete-input-file
echo "Uncompressed voices: $(find "$dir" -name '*.wav' | wc -l)"
