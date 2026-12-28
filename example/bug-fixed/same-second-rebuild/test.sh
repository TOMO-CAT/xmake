#!/usr/bin/env bash
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp xmake.lua "$work"
cd "$work"

cat > main.c <<'C'
#include <stdio.h>
int value(void);
int main(void) { printf("%d\n", value()); }
C
echo '#define VALUE 1' > value.h
echo '#include "value.h"' > value.c
echo 'int value(void) { return VALUE; }' >> value.c

xmake f -y --ccache=n --sccache=n --xcache=y --xcachedir=cache
xmake -y
app=$(find build -type f -name app)
mainobj=$(find build -type f -name main.c.o)
test "$("$app")" = 1

# Fix all inputs and outputs to one instant, then advance just one input by 1 ns.
advance() {
    touch -d @1700000000.123456789 main.c value.c value.h
    find build -type f -exec touch -d @1700000000.123456789 {} +
    touch -d @1700000000.123456790 "$1"
}

echo '#define VALUE 2' > value.h
advance value.h
xmake -v
test "$("$app")" = 2

# A cache hit must reach both the archive and the executable even when
# build hooks backdate both the restored object and the new archive.
touch coarse
echo '#define VALUE 1' > value.h
advance value.h
xmake -v | tee cache.log
grep -q '^cache hit: 1$' cache.log
test "$("$app")" = 1
rm coarse

sed -i 's/return VALUE;/return VALUE + 2;/' value.c
advance value.c
xmake -v
test "$("$app")" = 3

# An externally replaced object should trigger only a relink.
cc -x c -c - -o "$mainobj" <<'C'
#include <stdio.h>
int main(void) { puts("42"); }
C
advance "$mainobj"
xmake -v | tee link.log
if grep -E 'compiling\.|archiving\.' link.log; then
    exit 1
fi
test "$("$app")" = 42

# Equal timestamps on the next build must not trigger any extra work.
xmake -v | tee noop.log
if grep -E 'compiling\.|archiving\.|linking\.' noop.log; then
    exit 1
fi
