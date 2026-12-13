# init install = user config not included yet; reruns skip this block
if ! grep -q '^Include = .*/pacman/pacman.conf' /etc/pacman.conf; then
  # on init install remove hooks setting otherwise if pacman fails its gonna
  # owerwrite the files, which is inconvenient. After successful bootstrap i see
  # that change anyway and remove it.
  sed -i '/HookDir/d' $DOTFILES_PATH/.config/pacman/pacman.conf

  # add user config to main pacman conf (repo path: ~/.config isn't stowed yet)
  sudo sed -i "/^Architecture/ a\Include = $DOTFILES_PATH/.config/pacman/pacman.conf" \
    /etc/pacman.conf
fi

# add multilib repos
grep -q '^[[:space:]]*\[multilib\]' /etc/pacman.conf || echo '
	[multilib]
	Include = /etc/pacman.d/mirrorlist' | sudo tee -a /etc/pacman.conf

# refresh all repos
sudo pacman -Syu --noconfirm
