alias vv='nvim'
alias svv='sudo nvim'
alias cat='batcat'

gom() {
  defbranch=$(basename $(git symbolic-ref refs/remotes/origin/HEAD))
  git fetch --all --tags && git checkout $defbranch && git rebase origin/$defbranch
}
