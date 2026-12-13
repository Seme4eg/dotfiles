# enable and start all user systemd services

# skip templates (foo@.service), they need an instance name
find $HOME/.config/systemd/user/ -type f ! -name '*@.*' -printf "%f\n" |
  xargs -I {} systemctl --user enable --now {}

systemctl --user enable --now syncthing.service
systemctl --user enable --now udiskie.service
systemctl --user enable --now mpd.service
systemctl --user enable --now mpd-mpris.service
systemctl --user enable --now update_lsps.timer
systemctl --user enable --now hyprpaper.service
systemctl --user enable --now foot-server.service
