# earlyoom -h
# without this change notifications won't work
# https://github.com/rfjakob/earlyoom/issues/270#issuecomment-1155020972
# drop-in: package upgrades overwrite the unit file itself
sudo mkdir -p /etc/systemd/system/earlyoom.service.d
printf '[Service]\nDynamicUser=false\n' |
  sudo tee /etc/systemd/system/earlyoom.service.d/no-dynamic-user.conf >/dev/null

echo EARLYOOM_ARGS=-m 5 -r 3600 -n \
  --avoid '(^|/)(init|systemd|Hyprland|sshd)$$' \
  --prefer '(^|/)(emacs|brave-origin|steam|element)$$' |
  sudo tee /etc/default/earlyoom >/dev/null

sudo systemctl enable earlyoom.service
sudo systemctl restart earlyoom.service
