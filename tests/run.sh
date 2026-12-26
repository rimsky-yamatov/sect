#!/bin/sh
# usage: tests/run.sh [emulator]
cd "$(dirname "$0")/.." || exit 1
EMU=${1:-emu2}
mkdir -p build
ng=0; n=0
for f in tests/*.sect examples/*.sect; do
  [ -f "$f" ] || continue
  b=${f%.sect}; n=$((n+1))
  in=/dev/null; [ -f "$b.in" ] && in=$b.in
  "$EMU" sect.com < "$f" > build/p.com
  "$EMU" build/p.com < "$in" > build/p.out
  cmp -s build/p.out "$b.out" || { echo "NG $f"; ng=$((ng+1)); }
done
echo "$n tests, $ng failed"
[ $ng -eq 0 ]
