# create all needed dirs
mkdir -p $HOME/.local/share/applications
mkdir -p $HOME/.local/share/fonts
mkdir -p $HOME/.local
mkdir -p $HOME/.ssh
# otherwise msmtp fails to create logfile
mkdir -p $HOME/.cache/msmtp
# otherwise mpd fails to open its log and db
mkdir -p $HOME/.local/share/mpd
# https://github.com/lutris/docs/blob/master/WineDependencies.md#archendeavourosmanjaroother-arch-derivatives
mkdir -p $HOME/.local/share/wineprefixes

# --merge: don't detach submodules whose branch is ahead of the recorded commit
git submodule update --init --recursive --merge

stow .

fc-cache
