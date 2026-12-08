# or otherwise unsave permissions
mkdir -p -m700 $HOME/.gnupg
sudo pacman -S --needed --noconfirm git stow git-crypt
[ -d .git/git-crypt/keys ] || git-crypt unlock
