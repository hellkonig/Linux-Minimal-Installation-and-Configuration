# Linux-Minimal-Installation-and-Configuration
This repository is a guidance to install basic linux system on laptops or personal computers and configure it into a fully functioning operation system.

## Pre installation

Reference
1. [Ubuntu UEFI Minimal Install](https://www.kgoettler.com/post/ubuntu-minimal/)
## Installation

## Post installation

### Configure your network (wired)
If you have a wired network connection, enter the following 
command.
```
ip link
```
to determine the interface name of your network adapter.

Replaceing interfacename in the following command with the name 
you retrieved 
```
systemctl enable dhcpcd@interfacename.service
```
to enable the ethernet connection.

### Configure your network (wireless) ###
If you have a wireless network, enter in the following commands
to enable it.
```
ip link
```
to determine the interface name of your network adapter.
```
pacman -S iw wpa_supplicant
```
to install the necessary software.
```
pacman -S dialog
```
to install the Wi-Fi menu.
```
pacman -S wpa_actiond
```
to install the software that allows you to automatically connect
to known networks.
```
systemctl enable netctl-auto@interfacename.service
```
to turn on the auto-connection service for your wireless adapter.

Next time you reboot, type
```
wifi-menu interfacename
```
to access the wireless menu for your adapter.
After you connect to the network for the first time, you will
be automatically connected for subsequent boots.

### Set the timezone

### Sync the time and date with Network Time Protocal 
Installed the required package
```
pacman -Syu ntp
```
Enable it at boot so every time you boot the system the clock will be synchronized
```
systemctl enable ntpd.service
```
Start it immediately
```
systemctl start ntpd.service
```

### Brightness Adjustment
If you install i3 as your window manager on your laptop, you probably find your screen is too bright and no way to change it. You have to call some intrinsic program to do it, like what I did:
```
sudo tee /sys/class/backlight/intel_backlight/brightness <<< 400
```
You can run this command on your command line, or put it in one bash script so that you can run it repeatly without too many typing.

### Font Configuration

References
1. [Linux 桌面玩家指南：04. Linux 桌面系统字体配置要略](https://www.cnblogs.com/youxia/p/LinuxDesktop004.html)
2. [Linux字体美化实战(Fontconfig配置)](http://www.jinbuguo.com/gui/linux_fontconfig.html)

### Chinese input method installation (for Sway/Wayland)

Install fcitx5 and Chinese input method addons:
```bash
sudo apt install --no-install-recommends fcitx5 fcitx5-config-qt fcitx5-frontend-all
sudo apt install fcitx5-chinese-addons
sudo apt install qt6-wayland
```

Run `fcitx5-config-qt` to configure input methods. Click the `+` button to add Chinese input methods (e.g., Pinyin).

The fcitx5 tray icon will appear in the waybar. Use `Ctrl+Space` (default) to toggle between English and Chinese input.

References
1. [Fcitx5 Chinese Input Setup on Ubuntu for Gaming](https://leimao.github.io/blog/Ubuntu-Gaming-Chinese-Input/)

### Swap Ctrl and Caps Lock

Caps Lock key is one of the best positioned keys in the keyboards, but it is seldom utilized. While Ctrl is often utilized for Linux command line and some popular editors, it is best to swap these two keys to make life easy.

A simple way is using `xmodmap`. You need to create a text file  (e.g. you can name it as `.Xmodmap`) and put the following lines in the file:
```
!Swap Caps Lock with the Left Control key
remove Lock = Caps_Lock
remove Control = Control_L
keysym Caps_Lock = Control_L
keysym Control_L = Caps_Lock
add Lock = Caps_Lock
add Control = Control_L
```
After this we just need to run the following to apply the changes:
```
xmodmap ~/.Xmodmap
```

The problem for the method above is you have to run the command every time you start your computer or you plug in your keyboard. 
A fundamental way to swap Ctrl and Caps Lock is swaping the keycodes, that are emitted by those buttons. In the file `/usr/share/X11/xkb/keycodes/evdev`, find and modify the two lines:
```
<CAPS> = 37; //66;
<LCTL> = 66; //37;
```
You also need to log off from the window manager (X window system) to apply the changes.

References
1. [Making better use of the Caps Lock key in Linux](https://www.jveweb.net/en/archives/2010/11/making-better-use-of-the-caps-lock-key-in-linux.html)
2. [Keycodes swap](https://askubuntu.com/a/1006087)

## Dotfiles Setup

This repository uses [GNU Stow](https://www.gnu.org/software/stow/) to manage configuration files. Stow creates symlinks from your home directory to the config files in this repo, making it easy to version control and update your dotfiles.

### Install Stow

**Debian/Ubuntu:**
```bash
sudo apt install stow
```

**Arch Linux:**
```bash
sudo pacman -S stow
```

### Clone and Setup

```bash
# Clone the repository
git clone https://github.com/hellkonig/Linux-Minimal-Installation-and-Configuration.git ~/dotfiles
cd ~/dotfiles

# Stow all packages
stow -t ~ alacritty bash fcitx5 firefox fontconfig gtk-3.0 gtk-4.0 nvim sway themes waybar wofi
```

### Available Packages

| Package | Description | Config Location |
|---------|-------------|-----------------|
| `alacritty` | Terminal emulator | `~/.config/alacritty/` |
| `bash` | Bash configuration | `~/.bashrc`, `~/.bash_profile` |
| `fcitx5` | Chinese input method (Sway) | `~/.config/sway/config.d/fcitx5.conf` |
| `firefox` | Conservative privacy and performance baseline | `~/.config/firefox/` |
| `fontconfig` | Font configuration | `~/.config/fontconfig/` |
| `gtk-3.0` | GTK3 theme settings | `~/.config/gtk-3.0/` |
| `gtk-4.0` | GTK4 theme settings | `~/.config/gtk-4.0/` |
| `nvim` | Neovim editor | `~/.config/nvim/` |
| `sway` | Wayland window manager and desktop portal routing | `~/.config/sway/`, `~/.config/xdg-desktop-portal/sway-portals.conf` |
| `themes` | Nord-Darker base themes for GTK3 and GTK4 | `~/.themes/` |
| `waybar` | Status bar for Wayland | `~/.config/waybar/` |
| `wofi` | Application launcher | `~/.config/wofi/` |

### Managing Packages

```bash
# Stow specific packages only
stow -t ~ fcitx5 sway waybar wofi

# Remove (unstow) a package
stow -t ~ -D alacritty

# Restow (refresh all links)
stow -t ~ -R sway

# Dry run (see what would happen without making changes)
stow -t ~ -n sway
```

### Nord GTK Theme

Stow `themes`, `gtk-3.0`, `gtk-4.0`, and `sway` together. Sway applies
`Nord-Darker` and `prefer-dark` to the desktop settings on startup and reload;
Wayland applications can use these settings in preference to `settings.ini`.
The helper uses Python 3 and its GIO bindings (`python3-gi` on Debian), without
requiring the `gsettings` command. To apply it immediately:

```bash
"$HOME/.config/sway/scripts/apply-gtk-theme.sh"
```

The GTK4 overrides target GTK 4.16+ and support libadwaita's CSS color variables.
After editing GTK CSS, reopen affected applications. For Firefox's portal file
picker, close any open file dialog and reload its separate service:

```bash
systemctl --user restart xdg-desktop-portal-gtk.service
```

### Local Wallpaper

Sway loads `$HOME/Pictures/wallpapers/current` on startup and reload, scaling
the image to fill each display. Images stay outside this repository. Put your
wallpapers in `$HOME/Pictures/wallpapers/`, then select one with a symlink
(replace `example.jpg` with your image's filename):

```bash
mkdir -p "$HOME/Pictures/wallpapers"
ln -sfn example.jpg "$HOME/Pictures/wallpapers/current"
swaymsg reload
```

Run the symlink and reload commands again to change wallpapers. If the selected
image is unavailable, Sway uses the Nord Darker background color `#21252D`.

### Video Playback and Idle Locking

Sway locks after five minutes of inactivity and suspends after ten minutes.
Applications can hold a Wayland idle inhibitor while a video is playing, so
watching a video does not require mouse or keyboard input to keep the session
awake.

The `sway` package includes a Sway-specific `sway-portals.conf` that disables
the GTK Inhibit portal. That backend relies on GNOME SessionManager or a
ScreenSaver service, neither of which runs in this setup. It can report success
without inhibiting idle, preventing Firefox from trying its native Wayland
fallback. Other portal interfaces keep the usual `wlr;gtk` backend preference.
See the [upstream GTK portal issue](https://github.com/flatpak/xdg-desktop-portal-gtk/issues/465).

After updating an existing installation, link the new portal configuration and
restart the portal service with any screen sharing or file dialogs closed:

```bash
stow -t ~ -R sway
systemctl --user restart xdg-desktop-portal.service
```

Fully quit and reopen Firefox so it selects the working inhibition backend.
Use native Wayland mode (`Window Protocol: wayland` in `about:support`). Check
that a visible playing video stays awake beyond five minutes, then pause it
and check that normal idle locking returns. To inspect application inhibitors,
find Firefox's `idle_inhibitors.application` field in the window tree:

```bash
swaymsg -t get_tree
```

### Firefox Privacy and Performance Baseline

The Firefox package keeps a small `user.js` in version control without storing
the generated profile name or mutable browser data. Stow the package, then link
the file into Firefox's install-selected profile:

```bash
stow -t ~ firefox
~/.config/firefox/install-user-js.sh
```

The installer refuses to overwrite an existing `user.js`. Restart Firefox after
installing or changing the preferences. Firefox copies `user.js` values into the
profile's `prefs.js`; removing a setting from `user.js` does not automatically
restore that preference to its default.

The performance settings retain normal session restore while limiting closed-tab
state kept between launches. On Linux, inactive tabs may also be unloaded
automatically during genuine memory pressure and will reload when selected.

### Important Notes

- **Backup:** If a config directory already exists (e.g., `~/.config/alacritty`), back it up first:
  ```bash
  mv ~/.config/alacritty ~/.config/alacritty.backup.$(date +%Y%m%d)
  ```
- **Target directory:** Always use `-t ~` to ensure symlinks are created in your home directory
- **Relative paths:** Stow uses relative paths, so your home directory can move between systems
