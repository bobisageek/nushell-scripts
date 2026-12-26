# aliases for git commands

export alias ga. = ^git add .
export alias gca = ^git commit -a
export alias gcb = ^git checkout -b
export alias gco = ^git checkout
export alias gst = ^git status
export alias gdh = ^git diff HEAD
export alias gdhi = tuicr -w
export alias gb = ^git branch
export alias gbl = ^git branch --format='%(refname:short)'

export def gbc [] { ^git branch --show-current | str trim }

export def gbf [] {
  let local = (^git for-each-ref --format='%(refname:lstrip=2)' refs/heads | lines)
  let remote = (^git for-each-ref --format='%(refname:lstrip=2)' --exclude='refs/remotes/*/HEAD' refs/remotes
    | lines
    | split column '/' remote branch --number 2
    | where branch not-in $local
    | group-by branch
    | transpose branch refs
    | sort-by branch
    | each {|group| $'($group.branch)(char tab)[($group.refs | get remote | uniq | str join ", ")]' })
  let selection = ($local | append $remote | str join (char newline)
    | ^fzf --no-sort --layout=reverse --delimiter='\t' --nth=1 --accept-nth=1
    | complete)
  if $selection.exit_code != 0 {
    return
  }
  let branch = ($selection.stdout | str trim)
  if ($branch | is-not-empty) {
    gco $branch
  }
}

export def gbff [] {
  git fetch --all; gbf
}

export def "g cleanup" [] {
  gbl | do -c { fzf -m } | lines | each { ^git branch -D $in }
}

export def gcp [] {
  gca; git push
}

export def "g finish" [] {
    let cb = (git branch --show-current); git checkout main; git pull; git branch -d $cb
}

export def "g up" [branch = 'main', remote = 'origin'] {
  git fetch $remote $"($branch):($branch)"
}


