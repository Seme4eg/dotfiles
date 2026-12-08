# Install all pacman packages

sudo pacman -Syu --needed --noconfirm - <$DOTFILES_PATH/.local/share/pkgspacman

tldr --update

# change shell to zsh, we need those env vars
# TODO: on next install - see which vars explicitly you need for installation
[ "$(getent passwd $USER | cut -d: -f7)" = /usr/bin/zsh ] || chsh -s /usr/bin/zsh
