# Info

## data transfer

```sh
rsync -avzP /home/what cachyos:/home/where
```

## `cachyos`

### Initial script

```sh
sudo pacman -S --noconfirm keepassxc restic zed telegram-desktop ttf-fira-code ttf-firacode-nerd ghostty zsh \
cachyos-zsh-config opencode-desktop discord
sudo pacman -S --needed --noconfirm sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg qt6-imageformats
sudo pacman -S paru
paru -S voxtype-bin
paru -S telegram-desktop-bin
sudo sh -c 'grep -q "^en_GB.UTF-8 UTF-8" /etc/locale.gen || echo "en_GB.UTF-8 UTF-8" >> /etc/locale.gen; \
locale-gen && sed -i "s/^LC_TIME=.*/LC_TIME=en_GB.UTF-8/" /etc/locale.conf'
chsh -s $(which zsh)
fc-cache -fv
mkdir -p ~/install/
mkdir -p ~/all_notes/
cd ~/install/
git clone git@github.com:uiriansan/SilentSDDM.git
cd ~/install/SilentSDDM
sudo mkdir -p /usr/share/sddm/themes/silent
sudo cp -rf . /usr/share/sddm/themes/silent/
sudo cp -r /usr/share/sddm/themes/silent/fonts/* /usr/share/fonts/
sudo cp -f /etc/sddm.conf /etc/sddm.conf.bkp
printf "[Theme]\nCurrent=silent\n" | sudo tee -a /etc/sddm.conf > /dev/null
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon
mkdir -p "$HOME/.config/nix/" && \
cp ~/.config/nix/nix.conf "~/.config/nix/nix.conf.bak_$(date +%Y%m%d_%H%M%S)"
echo "experimental-features = nix-command flakes" | tee -a ~/.config/nix/nix.conf > /dev/null
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager && \
nix-channel --update && \
nix run home-manager switch -- -b backup --flake ~/.dotfiles#zimkaa && \
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#zimkaa
mkdir -p ~/Pictures/screenshot
cp ~/.config/niri/cfg/misc.kdl ~/.config/niri/cfg/misc.kdl.bak_$(date +%Y%m%d_%H%M%S)
sed -i -E 's|^([[:space:]]*screenshot-path).*|\1 "~/Pictures/screenshot/Screenshot_%Y-%m-%d:%H-%M-%S.png"|' ~/.config/niri/cfg/misc.kdl
cp ~/.config/niri/cfg/keybinds.kdl ~/.config/niri/cfg/keybinds.kdl.bak_$(date +%Y%m%d_%H%M%S)
sed -i '/Mod+Return.*hotkey-overlay-title/ { r ./scripts/niri/keybinds.kdl
d; }' ~/.config/niri/cfg/keybinds.kdl
cp ~/.config/niri/cfg/rules.kdl ~/.config/niri/cfg/rules.kdl.bak_$(date +%Y%m%d_%H%M%S)
cat ~/.dotfiles/scripts/niri/rules.kdl | sudo tee -a ~/.config/niri/cfg/rules.kdl > /dev/null
cp ~/.config/niri/cfg/input.kdl ~/.config/niri/cfg/input.kdl.bak_$(date +%Y%m%d_%H%M%S)
cat ~/.dotfiles/scripts/niri/input.kdl | sudo tee ~/.config/niri/cfg/input.kdl > /dev/null
tmux source ~/.config/tmux/tmux.conf
~/.tmux/plugins/tpm/bin/install_plugins
~/.tmux/plugins/tpm/bin/update_plugins all
```

### locale

```sh
sudo vim /etc/locale.gen
```

```text
en_GB.UTF-8 UTF-8
```

Generate

```sh
sudo locale-gen
```

Change `/etc/locale.conf`

```text
LC_TIME=en_GB.UTF-8
```

### `paru`

```sh
sudo pacman -S paru
```

### local VM `quickemu`

```sh
paru -S quickemu
```

### Local text-to-speach and speach-to-text

```sh
sudo pacman -S --needed git curl openssh alsa-utils pipewire-alsa
opencode --version
speaker-test -t sine -l 1
```

### `Telegram`

```sh
sudo pacman -S telegram-desktop
```

Or in trouble
Find which Version is bad and wait until it is not updated

```sh
checkupdates && pacman -Si telegram-desktop --dbpath /tmp/checkup-db-$(id -u) | grep -E 'Version|Repository'
```

OR install from paru

```sh
paru -S telegram-desktop-bin
```

### `restic` backup service

```sh
sudo pacman -S restic
```

### `keepass` password manager

```sh
sudo pacman -S keepassxc
```

### `discord`

```sh
sudo pacman -S discord
```

### `opencode`

```sh
sudo pacman -S opencode-desktop
```

### `Zed`

```sh
sudo pacman -S zed
```

### Terminal `ghostty` and Shell `zsh`

```sh
sudo pacman -S ghostty zsh cachyos-zsh-config
chsh -s $(which zsh)
```

### `niri`

Default config here

```sh
la /etc/skel/.config/niri
```

#### `Simple Desktop Display Manager` config [SDDM](https://github.com/uiriansan/SilentSDDM)

```sh
mkdir -p ~/install/
cd ~/install/
sudo pacman -S --needed sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg qt6-imageformats --noconfirm
git clone git@github.com:uiriansan/SilentSDDM.git
cd ~/install/SilentSDDM
sudo mkdir -p /usr/share/sddm/themes/silent
sudo cp -rf . /usr/share/sddm/themes/silent/
sudo cp -r /usr/share/sddm/themes/silent/fonts/* /usr/share/fonts/
sudo cp -f /etc/sddm.conf /etc/sddm.conf.bkp
sudo vim /etc/sddm.conf
```

Add this

```text
[Theme]
Current=silent
```

#### startup windows

Find out the name of the window

```sh
niri msg windows
```

Edit config `~/.config/niri/cfg/rules.kdl`

```text
    spawn-at-startup "Telegram"
    spawn-at-startup "brave-origin"
    spawn-at-startup "remmina"
    spawn-at-startup "obsidian"
    spawn-at-startup "zeditor"

    workspace "telegram"
    // Telegram отправляем на 1-й рабочий стол
    window-rule {
        match app-id="org.telegram.desktop"
        open-on-workspace "telegram"
        open-maximized true
    }

    workspace "browser"
    // Firefox
    window-rule {
        match app-id="firefox"
        open-on-workspace "browser"
        open-maximized true
    }

    // Brave
    window-rule {
        match app-id="brave-origin"
        open-on-workspace "browser"
        open-maximized true
    }

    workspace "remmina"
    // Remmina
    window-rule {
        match title="Remmina Remote Desktop Client"
        open-on-workspace "remmina"
        open-maximized true
    }

    workspace "wisdom"
    // Obsidian
    window-rule {
        match app-id="obsidian"
        open-maximized true
        open-on-workspace "wisdom"
    }

    workspace "IDE"
    // Zed
    window-rule {
        match app-id="Zed"
        open-on-workspace "IDE"
        open-maximized true
    }
```

#### fonts

```sh
sudo pacman -S ttf-firacode-nerd
fc-cache -fv
```

#### screenshots

```sh
mkdir -p ~/Pictures/screenshot
```

Need to file `~/.config/niri/cfg/misc.kdl` replace `screenshot-path`

```text
screenshot-path "~/Pictures/screenshot/Screenshot_%Y-%m-%d:%H-%M-%S.png"
```

#### terminal `~/.config/niri/cfg/keybinds.kdl`

```text
    // Mod+Return                          hotkey-overlay-title="Open Terminal: Alacritty" { spawn "alacritty"; }
    Mod+Return                          hotkey-overlay-title="Open Terminal: Ghostty" { spawn "ghostty"; }
```

#### config text input `~/.config/niri/cfg/input.kdl`

```text
input {
    keyboard {
        xkb {
            //If you want to overwrite your keyboard layout,
            // uncomment the line below and change the layout accordingly.
            //layout "us" // Use the American keyboard layout
        layout "us,ru"

        options "grp:alt_shift_toggle"
        }
        track-layout "window" // In each window, they use their own layout
        numlock // Enable numlock on startup
    }

    touchpad {
        tap // Enable tap-to-click
        natural-scroll // Enable natural (macOS-style) scrolling
    }

    mouse {
        // If you want to disable Mouse Acceleration,
        // uncomment the lines below.
        //accel-profile "flat"
        //accel-speed 0.0
    }

    focus-follows-mouse // Automatically focus windows under the mouse pointer
    workspace-auto-back-and-forth // Enable workspace back & forth switching
}
```

### ssh connection

```sh
sudo vim /etc/ssh/sshd_config
```

Add this:

```text
PubkeyAuthentication yes

# AuthorizedKeysFile    .ssh/authorized_keys
AuthorizedKeysFile .ssh/authorized_keys_static
```

```sh
cp ~/.ssh/authorized_keys ~/.ssh/authorized_keys_static && \
chown 0600 ~/.ssh/authorized_keys_static
```
