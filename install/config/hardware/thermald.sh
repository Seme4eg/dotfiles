# thermald --adaptive: Linux stand-in for Intel DTT, raises PL1 from Lenovo's
# static 16-18W up to its own GDDV tables (28W effective). AC only: on battery
# firmware's PL1 stays.

sudo mkdir -p /etc/systemd/system/thermald.service.d
sudo tee /etc/systemd/system/thermald.service.d/ac-only.conf >/dev/null <<'EOF'
[Unit]
ConditionACPower=true
EOF

sudo tee /etc/udev/rules.d/99-thermald-ac.rules >/dev/null <<'EOF'
SUBSYSTEM=="power_supply", KERNEL=="ADP1", ACTION=="change", ATTR{online}=="1", RUN+="/usr/bin/systemctl --no-block start thermald.service"
SUBSYSTEM=="power_supply", KERNEL=="ADP1", ACTION=="change", ATTR{online}=="0", RUN+="/usr/bin/systemctl --no-block stop thermald.service"
EOF

sudo systemctl daemon-reload
sudo udevadm control --reload
sudo systemctl enable --now thermald.service
