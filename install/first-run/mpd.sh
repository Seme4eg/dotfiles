mkdir -p ${XDG_DATA_HOME:-$HOME/.local/share}/mpd
systemctl --user restart mpd.service
systemctl --user --now enable mpd.service
