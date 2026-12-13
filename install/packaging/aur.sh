# Install all AUR packages

export MAKEFLAGS="-j$(nproc)"
# yay config's answerdiff All prompts even with --noconfirm
yay -S --needed --noconfirm --answerdiff None - <$DOTFILES_PATH/.local/share/pkgsaur
