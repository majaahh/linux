#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only

TMP_DIR="/tmp"

BASE="$TMP_DIR/regenerate-personal-fragments-base.config"
UPDATED="$TMP_DIR/regenerate-personal-fragments-updated.config"

make KCONFIG_CONFIG="$BASE" x86_64_defconfig || exit 1

for f in "personal.config" "thinkpad-t470s.config" "x99-p4.config"; do
    cp "$BASE" "$UPDATED" || exit 1

    make ARCH=x86 KCONFIG_CONFIG="$UPDATED" "$f" || exit 1

    awk '
      function option(line) {
        sub(/^# /, "", line)
        sub(/[= ].*$/, "", line)
        return line
      }
      FILENAME == ARGV[1] { requested[option($0)] = 1; next }
      FILENAME == ARGV[2] { baseline[$0] = 1; next }
      /^(# )?CONFIG_/ && option($0) in requested && !($0 in baseline)
      ' "arch/x86/configs/$f" "$BASE" "$UPDATED" > "$TMP_DIR/$f" || exit 1

      cp "$TMP_DIR/$f" "arch/x86/configs/$f" || exit 1

      if [[ "$f" == "personal.config" ]]; then
          cp "$UPDATED" "$BASE" || exit 1
      fi
done

rm -f "$BASE" "$BASE.old" "$UPDATED" "$UPDATED.old"
