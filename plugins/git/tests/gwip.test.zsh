#!/usr/bin/env zsh

emulate -LR zsh

plugin=${1:-${0:A:h:h}/git.plugin.zsh}
plugin=${plugin:A}
compdef() { :; }
source "$plugin"

typeset -a calls
typeset -i add_status=37
git() {
  calls+=("$1")
  case $1 in
    add) return $add_status ;;
    commit) return 0 ;;
  esac
}

eval 'gwip'
result=$?
if (( result != 37 )) || [[ "${(j: :)calls}" != add ]]; then
  print -u2 'gwip did not stop after staging failed'
  exit 1
fi

calls=()
add_status=0
eval 'gwip' || exit 1
if [[ "${(j: :)calls}" != "add commit" ]]; then
  print -u2 'gwip did not commit after successful staging'
  exit 1
fi
