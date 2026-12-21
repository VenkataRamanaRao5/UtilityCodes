interactive_checkout() {
  branches_file="$(git rev-parse --git-dir)/.BRANCHES"
  mapfile -t branches <<< "$1"

  if [[ "${#branches[@]}" == 1 ]]; then 
    SELECTED_BRANCH="${branches[0]#[*+ ] }"
  else
    printf "%s\n" "${branches[@]}" > "$branches_file"
    vi \
      -c "hi CursorLine cterm=inverse gui=inverse"\
      -c "set cul"\
      -c "noremap <CR> i:<Esc>:wq<CR>"\
      "$branches_file"
      
    mapfile -t branches < "$branches_file"
    for branch in "${branches[@]}"; do
      if [[ "$branch" == :* ]]; then
        marker_stripped="${branch/:/}"
        SELECTED_BRANCH="${marker_stripped//[*+ ]/}"
        break
      fi
    done

    rm "$branches_file"
  fi
  git checkout "$SELECTED_BRANCH"
  
}

checkout() {
  arg="$1"
  if [[ "$arg" == "-" ]]; then
    git checkout -
  else
    matching_branches="$(git branch | grep "$arg")"
    if [[ -z $matching_branches ]]; then
      echo "No branch found containing $arg in its name"
    else
      interactive_checkout "$matching_branches"
    fi
  fi
}