#!/bin/sh
# Claude Code status line script

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
model=$(echo "$input" | jq -r '.model.display_name // ""')

# Path display: under ~/code, show "{project} ./relative"; otherwise tilde-shorten
home="$HOME"
code_root="$home/code"
if [ "${cwd#$code_root/}" != "$cwd" ]; then
  rest="${cwd#$code_root/}"
  project="${rest%%/*}"
  if [ "$rest" = "$project" ]; then
    short_cwd="$project"
  else
    short_cwd="$project ./${rest#*/}"
  fi
else
  short_cwd="${cwd/#$home/~}"
fi

# Get git branch (skip optional locks to avoid contention)
git_branch=""
if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  git_branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
fi

# Build status parts
parts=""

# Directory
parts=$(printf '\033[34m%s\033[0m' "$short_cwd")

# Git branch
if [ -n "$git_branch" ]; then
  parts=$(printf '%s \033[35m(%s)\033[0m' "$parts" "$git_branch")
fi

# Model
if [ -n "$model" ]; then
  parts=$(printf '%s \033[36m%s\033[0m' "$parts" "$model")
fi

printf '%s' "$parts"
