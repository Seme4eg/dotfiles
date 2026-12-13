export YAYDIR=$HOME/.cache/yay
# bootstrap only: once installed yay updates itself and YAYDIR is its build cache
if ! command -v yay >/dev/null; then
  if [ -d "$YAYDIR" ]; then
    rm -rf $YAYDIR
  fi

  mkdir -p $YAYDIR
  git clone https://aur.archlinux.org/yay.git $YAYDIR
  # repo makepkg.conf (!debug): ~/.config isn't stowed yet
  (cd $YAYDIR && XDG_CONFIG_HOME=$DOTFILES_PATH/.config makepkg -si --noconfirm)
fi
yay --version
