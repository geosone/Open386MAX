#!/bin/bash
# Host test of the DR DOS GOTO/:label handling and the FreeDOS "12?" prefixes
# of MAXIMIZE (QUILIB/MBPARSE.C:  cfg_keyword, cfg_flow, cfg_forme):  the
# functions are cut out of the source and compiled with gcc (_far and the
# OpenWatcom string functions mapped), CONFIG= set per case.
#
#   linux/test/cfgflow.sh
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
tr -d '\r\032' < "$ROOT/QUILIB/MBPARSE.C" | awk '
  /^unsigned cfg_keyword/ {on=1}
  /^int config_parse/ {on=0}
  on' | sed -e '/^static char flow_skip/!b' > "$T/funcs.c"
{
cat <<'H'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#define _far
#define stricmp strcasecmp
#define _fstrncpy strncpy
H
cat "$T/funcs.c"
cat <<'M'
int main (int argc, char **argv)
{
	char line[256];
	cfg_flow_reset ();
	while (fgets (line, sizeof line, stdin)) {
		line[strcspn (line, "\r\n")] = 0;
		printf ("%d %s\n", cfg_forme (line), line);
	}
	return 0;
}
M
} > "$T/t.c"
gcc -w -o "$T/t" "$T/t.c" || { echo "compile failed"; exit 1; }
fails=0
DR='DEVICE=A.SYS
SWITCH=1 2
GOTO %CONFIG%
:1
DEVICE=ONE.SYS
GOTO END
:2
DEVICE=TWO.SYS
:END
FILES=40'
FD='DEVICE=A.SYS
1?DEVICE=ONE.SYS
2?DEVICE=TWO.SYS
12?DEVICE=BOTH.SYS
FILES=40'
# $1 CONFIG (empty:  unset), $2 text, $3 what, $4 expected flags (a 0/1 per line)
run() {
    local got
    if [ -n "$1" ]; then got=$(echo "$2" | CONFIG="$1" "$T/t" | cut -c1 | tr -d '\n')
    else got=$(echo "$2" | env -u CONFIG "$T/t" | cut -c1 | tr -d '\n'); fi
    if [ "$got" = "$4" ]; then echo "  OK    $3"; else echo "  FAIL  $3 (got $got, want $4)"; fails=$((fails+1)); fi
}
run 1 "$DR" "DR DOS, GOTO %CONFIG% with CONFIG=1:  section 2 skipped" 1111110011
run 2 "$DR" "DR DOS, CONFIG=2:  section 1 and its GOTO skipped" 1110001111
run "" "$DR" "DR DOS, CONFIG unset:  GOTO END still jumps" 1111110011
run 3 "$DR" "DR DOS, CONFIG=3 (no label):  everything after the GOTO skipped" 1110000000
run 1 "$FD" "FreeDOS, CONFIG=1:  1? and 12? lines" 11011
run 2 "$FD" "FreeDOS, CONFIG=2:  2? and 12? lines" 10111
run "" "$FD" "FreeDOS, no choice:  as choice 0, no ?-line" 10001
echo "failures: $fails"
exit $((fails != 0))
