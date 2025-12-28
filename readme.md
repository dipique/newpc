# setup

``` powershell
  Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
  install winget
  winget install Microsoft.Powershell # we have a script to do this!
  winget install Git.Git
  refreshenv #?
  cd \
  md dev
  cd dev
  git clone https://github.com/dipique/newpc.git ./newpc
```