# My dotfiles

This directory contains the dotfiles for my system

## Requirements

Ensure you have the following installed on your system

### Git

```sh
sudo apt install git
```

### Nix [install](https://nixos.org/download/)

#### Linux

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon
```

##### Enable flakes

```sh
mkdir -p "$HOME/.config/nix/" && \
echo "experimental-features = nix-command flakes" | tee -a ~/.config/nix/nix.conf > /dev/null
```

##### Update system

```sh
sudo apt update -y && \
sudo apt upgrade -y && \
nix-channel --update && \
nix-collect-garbage -d && \
nix-store --gc && \
sudo apt autoremove -y && \
sudo apt autoclean -y && \
sudo apt clean -y && \
sudo journalctl --disk-usage && \
sudo journalctl --vacuum-time=3d && \
podman builder prune --all -f || echo "podman not installed" && \
df -h && \
rm -rf ~/.cache/oh-my-posh && \
source ~/.zshrc
```

#### Cachyos

##### Update system

```sh
sudo cachyos-rate-mirrors && \
paru && \
rm -rf ~/.cache/oh-my-posh && \
source ~/.zshrc || sr
```

OR

```sh
up
```

```sh
nix flake update --flake ~/.dotfiles && hms && sr
```

old version

```sh
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#zimkaa && \
source ~/.zshrc || sr
```

Local test programm

```sh
nix-channel --update && \
nix-shell -p amdgpu_top nvtopPackages.amd
```

##### useful things

###### memory usage

```sh
ps aux --sort=-%mem | awk 'NR<=11 {printf "%-10s %-10s %-10s %s\n", $1, $2, $4, $11}'
```

###### clear space

`Диск почти заполнен`

```sh
nix-collect-garbage -d && \
nix-store --gc && \
sudo paccache -r && \
sudo pacman -Rns $(pacman -Qdtq) || true && \
df -h
```

#### MacOS

```sh
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
```

##### Enable flakes global

```sh
echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf > /dev/null
```

## Installation

First, check out the dotfiles repo in your $HOME directory using git

```sh
cd ~
git clone git@github.com:zimkaa/.dotfiles.git
cd .dotfiles
```

## Helpful info

### Tmux

#### Install

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

#### Reread conf

```sh
tmux source ~/.config/tmux/tmux.conf
```

And install plugins

```sh
prefix + I
```

### Nvim spelling

#### Install node

```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
\. "$HOME/.nvm/nvm.sh"
nvm install 24

# Verify versions:
node -v # Should print "v24.10.0".
npm -v # Should print "11.6.1".
```

```sh
npm install -g cspell@latest
```

```sh
npm install -g @vlabo/cspell-lsp
```

Dictionary

```sh
```

## Usage

### Configuration

#### Clear old

```sh
nix-collect-garbage -d --delete-older-than 10d
```

```sh
home-manager expire-generations "-10 days"
```

#### MacOS conf

##### Switch

```sh
sudo darwin-rebuild switch --flake ~/.dotfiles#macpro
```

##### Update

```sh
nix flake update --flake ~/.dotfiles && \
sudo darwin-rebuild switch --flake ~/.dotfiles#macpro && \
rm -rf ~/.cache/oh-my-posh && \
source ~/.zshrc
```

#### Linux Cachyos `zimkaa`

install home-manager

```sh
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager && \
nix-channel --update && \
nix run home-manager switch -- -b backup --flake ~/.dotfiles#zimkaa && \
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#zimkaa
```

##### update whole system

```sh
sudo pacman -Syu
```

##### update packages

```sh
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#zimkaa && \
source ~/.zshrc || sr
```

##### kanata

```sh
sudo groupadd --system uinput 2>/dev/null || true
sudo usermod -aG input,uinput $USER
sudo modprobe uinput
echo 'KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"' | \
sudo tee /etc/udev/rules.d/99-input.rules > /dev/null
sudo udevadm control --reload-rules && sudo udevadm trigger
```

reboot pc

##### devpod

```sh
devpod provider add github.com/kuju63/devpod-provider-podman
```

#### Linux Cachyos `hp`

install home-manager

```sh
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager && \
nix-channel --update && \
nix run home-manager switch -- -b backup --flake ~/.dotfiles#hp && \
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#hp
```

##### update whole system

```sh
sudo pacman -Syu
```

##### update packages

```sh
nix flake update --flake ~/.dotfiles && hms && sr
```

old version

```sh
nix flake update --flake ~/.dotfiles && \
home-manager switch -b backup --flake ~/.dotfiles#hp && \
source ~/.zshrc || sr
```

##### kanata

```sh
sudo groupdel uinput 2>/dev/null
sudo groupadd --system uinput
sudo usermod -aG input $USER
sudo usermod -aG uinput $USER
sudo modprobe uinput
sudo tee /etc/udev/rules.d/99-input.rules > /dev/null <<EOF
KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
EOF
sudo udevadm control --reload-rules && sudo udevadm trigger
```

###### Mac

```shell
https://github.com/jtroo/kanata/blob/main/docs/setup-macos.md
```

```shell
sudo /Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager forceActivatea
```

3 строки аутпута с 3 процессами

```shell
sudo launchctl list | grep org.pqrs
```

##### devpod

```sh
devpod provider add github.com/kuju63/devpod-provider-podman
```

## See generations

```sh
sudo darwin-rebuild --list-generations
```

OR

```sh
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

```sh
sudo nix-env -p /nix/var/nix/profiles/system --delete-generations 10d && \
nix-env --delete-generations 10d && \
sudo nix-store --gc && \
sudo nix-store --optimise && \
brew cleanup -s && \
nix-collect-garbage -d
```

### Rollback

#### MacOS generation

```sh
sudo darwin-rebuild switch --rollback
```

#### Linux generation

```sh
home-manager switch --rollback
```

### Delete generation

```sh
sudo nix-env -p /nix/var/nix/profiles/system --delete-generations 133
```
