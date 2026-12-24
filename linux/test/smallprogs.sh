#!/bin/bash
# Smoke test of XLAT.COM and ROMSRCH.COM with 386MAX in QEMU, MS-DOS 6.22:
# XLAT's banner (it is run from MAX, standalone it only says what it is)
# and ROMSRCH's help screen with all its switches.  ROMSRCH's real search
# (/x, no switch) probes the BIOS and is not run here.
#
#   linux/test/smallprogs.sh
#
# Output (build/test-smallprogs/):  X1.TXT, R1.TXT
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BIN=$ROOT/build/bin
OUT=$ROOT/build/test-smallprogs
export MTOOLS_SKIP_CHECK=1
fails=0
rm -rf "$OUT"

check() {  # $1 file, $2 what, $3 grep pattern
    if grep -aq -e "$3" "$1"; then echo "  OK    $2"
    else echo "  FAIL  $2"; fails=$((fails+1)); fi
}

CFG='DOS=HIGH,UMB|DEVICE=C:\MAX\386MAX.SYS|FILES=40|SHELL=C:\COMMAND.COM C:\ /E:1024 /P'
AUTO='@ECHO OFF|C:\XLAT.COM > C:\X1.TXT|C:\ROMSRCH.COM /? > C:\R1.TXT|ECHO END>>C:\R1.TXT'
MEMSIZE=64 KEEP=1 TESTDIR=$OUT XFILES="$BIN/XLAT.COM $BIN/ROMSRCH.COM" CONFIG="$CFG" AUTO="$AUTO" \
    STEPS='sleep:40 text:end' timeout 300 "$ROOT/linux/test/dosboot.sh" msdos622 > /dev/null 2>&1
for f in X1 R1; do
    mcopy -n -i "$OUT/test.img@@32256" ::/$f.TXT - 2>/dev/null | tr -d '\r' > "$OUT/$f.TXT"
done
check "$OUT/X1.TXT" "XLAT banner" 'XLAT  -- Version'
check "$OUT/X1.TXT" "XLAT:  supplementary program" 'supplementary program'
check "$OUT/R1.TXT" "ROMSRCH help:  /x start address" '^/xF600'
for sw in a e pci inn n snn u w b '?'; do
    check "$OUT/R1.TXT" "ROMSRCH help:  /$sw" "^/$sw "
done
check "$OUT/R1.TXT" "ROMSRCH returns to DOS" '^END'
echo "failures: $fails"
exit $((fails != 0))
