#!/usr/bin/env zsh

emulate -LR zsh

plugin=${1:-${0:A:h:h}/git.plugin.zsh}
plugin=${plugin:A}
test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT
export ZSH_CACHE_DIR="$test_dir"
export GIT_CONFIG_GLOBAL="$test_dir/gitconfig"
export GIT_CONFIG_NOSYSTEM=1
compdef() { :; }
source "$plugin"

command git init -q "$test_dir/repo" || exit 1
cd "$test_dir/repo" || exit 1
command git config user.name 'Git Test' || exit 1
command git config user.email 'test@example.com' || exit 1
command git -c commit.gpgsign=false commit -q --allow-empty -m "--wip--" || exit 1
print -r -- staged > staged.txt
command git add -- staged.txt || exit 1
gunwipall || exit 1
if [[ $(command git diff --cached --name-only) != staged.txt ]]; then
  print -u2 'gunwipall unstaged changes without a non-WIP commit to reset to'
  exit 1
fi

command git -c commit.gpgsign=false commit -q -m base || exit 1
base=$(command git rev-parse HEAD) || exit 1
command git -c commit.gpgsign=false commit -q --allow-empty -m "--wip--" || exit 1
gunwipall || exit 1
if [[ $(command git rev-parse HEAD) != "$base" ]]; then
  print -u2 'gunwipall did not reset to the previous non-WIP commit'
  exit 1
fi

git() {
  case $1 in
    log) return 37 ;;
    *) command git "$@" ;;
  esac
}
gunwipall
result=$?
if (( result != 37 )); then
  print -u2 -r -- "gunwipall lost the Git lookup exit status: $result"
  exit 1
fi
