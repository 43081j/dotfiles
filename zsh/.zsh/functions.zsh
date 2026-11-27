function npm-upgrade() {
	npm rm $* && npm i $*;
}

function ppf() {
  PPROF_HEAP_OUT=heap.pb.gz PPROF_TIME_OUT=time.pb.gz npx pprof-it "$1"; go run github.com/google/pprof@latest -http=: time.pb.gz
}

function ppfm() {
  PPROF_HEAP_OUT=heap.pb.gz PPROF_TIME_OUT=time.pb.gz npx pprof-it "$1"; go run github.com/google/pprof@latest -http=: heap.pb.gz
}

function gppr() {
  local current=$(git branch --show-current)
  local merged
  merged=$(gh pr list --state merged --limit 1000 --json headRefName,headRefOid \
    -q '.[] | "\(.headRefName) \(.headRefOid)"') || return 1

  local branches=(${(f)"$(git for-each-ref refs/heads/ --format='%(refname:short) %(objectname)' \
    | grep -Fxf <(print -r -- "$merged") \
    | cut -d' ' -f1 \
    | grep -vFx -- "$current")"})

  if (( ${#branches} == 0 )); then
    echo "No merged branches to prune."
    return 0
  fi

  print -l -- $branches
  read -q "?Delete ${#branches} branch(es)? [y/N] " || { echo; return 0; }
  echo
  git branch -D -- $branches
}
