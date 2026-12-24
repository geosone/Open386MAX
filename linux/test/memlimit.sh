#!/bin/bash
# Test MEMLIMIT.EXE (limits the XMS/EMS memory 386MAX reports) with
# 386MAX in QEMU, MS-DOS 6.22 (MEM /C shows the numbers):
#
# * XMS=1024,0 EMS=100,0:  free XMS 1024KB, free EMS 100 pages (1,600K),
#   until REMOVE;  then the full values again;
# * MEMLIMIT REMOVE without MEMLIMIT resident:  the message.
#
#   linux/test/memlimit.sh
#
# Output (build/test-memlimit/):  ML.TXT, M1.TXT, M2.TXT (DOS output)
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BIN=$ROOT/build/bin
OUT=$ROOT/build/test-memlimit
export MTOOLS_SKIP_CHECK=1
fails=0
rm -rf "$OUT"

check() {  # $1 file, $2 what, $3 grep pattern
    if grep -aq -e "$3" "$1"; then echo "  OK    $2"
    else echo "  FAIL  $2"; fails=$((fails+1)); fi
}

CFG='DOS=HIGH,UMB|DEVICE=C:\MAX\386MAX.SYS|FILES=40|SHELL=C:\COMMAND.COM C:\ /E:1024 /P'
AUTO='@ECHO OFF|C:\MEMLIMIT.EXE REMOVE > C:\ML0.TXT|MEM /C > C:\M0.TXT|C:\MEMLIMIT.EXE XMS=1024,0 EMS=100,0 > C:\ML.TXT|MEM /C > C:\M1.TXT|C:\MEMLIMIT.EXE REMOVE >> C:\ML.TXT|MEM /C > C:\M2.TXT'
MEMSIZE=64 KEEP=1 TESTDIR=$OUT XFILES="$BIN/MEMLIMIT.EXE" CONFIG="$CFG" AUTO="$AUTO" \
    STEPS='sleep:40 text:end' timeout 300 "$ROOT/linux/test/dosboot.sh" msdos622 > /dev/null 2>&1
for f in ML0 ML M0 M1 M2; do
    mcopy -n -i "$OUT/test.img@@32256" ::/$f.TXT - 2>/dev/null | tr -d '\r' > "$OUT/$f.TXT"
done
check "$OUT/ML0.TXT" "REMOVE without MEMLIMIT resident" 'not resident'
check "$OUT/ML.TXT" "XMS limit set" 'XMS limit set'
check "$OUT/ML.TXT" "EMS limit set" 'EMS limit set'
check "$OUT/M1.TXT" "XMS free limited to 1024K" 'XMS).* 1,048,576$'
check "$OUT/M1.TXT" "EMS free limited to 100 pages" '(EMS) *1,638,400 (1,600K)'
check "$OUT/M0.TXT" "before:  XMS not limited" 'XMS).* 5[0-9],[0-9]*,[0-9]*$'
check "$OUT/M2.TXT" "after REMOVE:  XMS not limited" 'XMS).* 5[0-9],[0-9]*,[0-9]*$'
check "$OUT/M2.TXT" "after REMOVE:  EMS not limited" 'Freier Expansionsspeicher (EMS) *5[0-9],'
echo "failures: $fails"
exit $((fails != 0))
