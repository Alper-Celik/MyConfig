#!/usr/bin/env bash
# Show a jj revision's whole diff in one nvim instance: one tab per changed
# file, revision vs its parent. Usage: jj-dirdiff [REVSET] (default @).
# Materializes both sides with `jj file show` and drives nvim directly from
# the terminal -- no jj diff-tool or pager involved.
set -euo pipefail

rev=${1:-@}

jj root >/dev/null 2>&1 || {
  echo "jj-dirdiff: not in a jj repo" >&2
  exit 1
}
# `jj diff --summary` prints repo-root-relative paths
cd "$(jj root)"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# print the path of a temp file holding REV's version of PATH (empty when
# absent, e.g. the added/deleted side of a pair)
side() { # $1=revset $2=path
  local out
  out=$(mktemp "$tmp/sideXXXXXX")
  jj file show -r "$1" "$2" >"$out" 2>/dev/null || : >"$out"
  printf '%s\n' "$out"
}

pairs=()
re='^(.*)\{(.*) => (.*)\}$'
while IFS= read -r line; do
  status=${line:0:1}
  path=${line:2}
  case $status in
    A | M | D)
      l=$(side "$rev-" "$path")
      r=$(side "$rev" "$path")
      pairs+=("$l" "$r")
      ;;
    R)
      if [[ $path =~ $re ]]; then
        l=$(side "$rev-" "${BASH_REMATCH[1]}${BASH_REMATCH[2]}")
        r=$(side "$rev" "${BASH_REMATCH[1]}${BASH_REMATCH[3]}")
        pairs+=("$l" "$r")
      fi
      ;;
    *) ;;
  esac
done < <(jj diff -r "$rev" --summary)

((${#pairs[@]} == 0)) && {
  echo "jj-dirdiff: no changes in $rev" >&2
  exit 0
}

# vim single-quoted string: ' -> ''
vim_quote() { printf "'%s'" "${1//\'/\'\'}"; }

# first pair opens via `nvim -d`, the rest become tabs sourced at startup
args=(-d "${pairs[0]}" "${pairs[1]}")
if ((${#pairs[@]} > 2)); then
  script="$tmp/session.vim"
  for ((i = 2; i < ${#pairs[@]}; i += 2)); do
    {
      printf "execute 'tabedit' fnameescape(%s)\n" "$(vim_quote "${pairs[i]}")"
      printf "execute 'rightbelow vsplit' fnameescape(%s)\n" "$(vim_quote "${pairs[i + 1]}")"
      printf "windo diffthis\n"
    } >>"$script"
  done
  args+=(-S "$script")
fi

nvim "${args[@]}"
