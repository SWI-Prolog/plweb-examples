#!/bin/sh
# Part of SWI-Prolog examples
# Copyright (C): 2026, SWI-Prolog Solutions b.v.
# SPDX-License-Identifier: 0BSD
#
# Build the list of Prolog source files used to mine usage patterns.
#
#   tools/corpus.sh [ROOT ...]
#
# ROOTs default to $EXAMPLES_CORPUS_ROOTS or a set of directories that
# typically hold Prolog code.  Files are deduplicated by content, so
# copies (forks, debian/ trees, mirrors) count once.  Build directories,
# .git and files over 300 KB (mostly data) are skipped.
#
# Output: one absolute path per line in $EXAMPLES_CORPUS, by default
# ~/.cache/swipl-examples/corpus.txt

set -e

out="${EXAMPLES_CORPUS:-$HOME/.cache/swipl-examples/corpus.txt}"
mkdir -p "$(dirname "$out")"

if [ $# -eq 0 ]; then
    set -- ${EXAMPLES_CORPUS_ROOTS:-"$HOME/src" "$HOME/.local/share/swi-prolog/pack" "$HOME/site"}
fi

for root in "$@"; do
    [ -d "$root" ] && find "$(realpath "$root")" \
        \( -name .git -o -name 'build*' -o -name node_modules \
           -o -name debian -o -name tmp \) -prune -o \
        -type f -name '*.pl' -size -300k -print
done | tr '\n' '\0' | xargs -0 md5sum 2>/dev/null \
     | grep -v '^\\' | sort -k1,1 -u | cut -c35- > "$out.tmp"
mv "$out.tmp" "$out"
echo "$(wc -l < "$out") files in $out"
