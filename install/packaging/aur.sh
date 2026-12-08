# Install all AUR packages

export MAKEFLAGS="-j$(nproc)"
yay -S --needed --noconfirm - <$DOTFILES_PATH/.local/share/pkgsaur
