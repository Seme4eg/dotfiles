# Limine boot loader (UEFI, ESP mounted at /boot)
# https://wiki.archlinux.org/title/Limine
# Idempotent: on a fresh install the chroot steps from docs/arch.org are already
# done. limine.conf is regenerated on every run; only its cmdline is kept.

esp=/boot
dir=$esp/EFI/arch-limine
wallpaper=$HOME/Pictures/DCIM/wps/pc/tryingtofly/leaving_nadir_by_tryingtofly_db0nti8.jpg
# ~/Pictures is not restored yet on a fresh install
[[ -f $wallpaper ]] || wallpaper=${DOTFILES_PATH:-$HOME/dotfiles}/assets/wallpaper.jpg

sudo pacman -S --needed --noconfirm limine efibootmgr

sudo mkdir -p $dir
sudo cp /usr/share/limine/BOOTX64.EFI $dir/
[[ -f $wallpaper ]] && sudo cp "$wallpaper" $dir/wallpaper.jpg

# kernel params are edited in limine.conf, so keep them; on first run take the
# running kernel's, without the ones GRUB injects
cmdline=$(sed -n 's/^[[:space:]]*cmdline:[[:space:]]*//p' $dir/limine.conf 2>/dev/null | head -1) || true
[[ -n $cmdline ]] ||
  cmdline=$(sed -E 's/(^| )(BOOT_IMAGE|initrd)=[^ ]*//g; s/^ +//' /proc/cmdline)

[[ -f $dir/wallpaper.jpg ]] && wallpaper_conf="wallpaper: boot():/EFI/arch-limine/wallpaper.jpg
wallpaper_style: centered"

# theme: dark glass box over the centered wallpaper, colors sampled from it;
# term_margin is in pixels, sized for the 2880x1920 panel
cat <<EOF | sudo tee $dir/limine.conf
timeout: 3

$wallpaper_conf
interface_branding: Arch Linux
interface_branding_color: 55b5c7
interface_help_color: 7fa9b5
interface_help_color_bright: d58ad8
term_palette: 132932;d57a8a;7fd1b0;e0c08a;55b5c7;b48ce0;7fdcea;a2c4cc
term_palette_bright: 2e4f5e;f0a0ae;a6e8cc;f2d9a8;a2dee7;d6b8f5;b8eef5;e6f6f8
term_foreground: d6eef2
term_foreground_bright: ffffff
term_background: 300b1d25
term_background_bright: 255365
term_margin: 420
term_margin_gradient: 20

/Arch Linux
    protocol: linux
    path: boot():/vmlinuz-linux
    cmdline: $cmdline
    module_path: boot():/initramfs-linux.img
EOF

if ! efibootmgr | grep -q 'arch-limine'; then
  part=$(findmnt -no SOURCE $esp)
  sudo efibootmgr --create \
    --disk /dev/$(lsblk -no PKNAME $part) \
    --part $(</sys/class/block/${part#/dev/}/partition) \
    --label "Arch Linux Limine Boot Loader" \
    --loader '\EFI\arch-limine\BOOTX64.EFI' \
    --unicode
fi

# redeploy the EFI binary on limine upgrades
sudo mkdir -p /etc/pacman.d/hooks
cat <<EOF | sudo tee /etc/pacman.d/hooks/99-limine.hook
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = limine

[Action]
Description = Deploying Limine after upgrade...
When = PostTransaction
Exec = /usr/bin/cp /usr/share/limine/BOOTX64.EFI $dir/
EOF
