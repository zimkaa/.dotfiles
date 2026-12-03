# Info

## system

### `podman`

#### updated podman version

```error
/nix/store/ml8x1jki0s2s18923xp603wiz731s871-podman-5.8.8/libexec/podman/catatonit: No such file or directory: OCI runtime attempted to invoke a command that was not found
12:15:28 info : exit status 125
```

Just download old version or recreate container

```sh
OLD=/nix/store/ml8x1jki0s2s18923xp603wiz731s871-podman-5.8.8
nix-store --realise "$OLD"
ls -l "$OLD/libexec/podman/catatonit"
```

### `nix home-manager` update

If you see these lines, do that

```sh
This non-NixOS system is not yet set up to use the GPU
with Nix packages. To set up GPU drivers, run
  sudo /nix/store/mh26rsim0zzaizcp2d5fkbxxj1hqlvpf-non-nixos-gpu/bin/non-nixos-gpu-setup
```

### `obsidian`

#### black window

```sh
rm -rf ~/.config/obsidian/"Code Cache"
```

### `pacman`

```text
:: Synchronizing package databases...
error: failed to synchronize all databases (unable to lock database)
```

```sh
pgrep -a pacman; pgrep -a paru; pgrep -a yay
```

if empty then

```sh
sudo rm /var/lib/pacman/db.lck
sudo pacman -Syu
```

Look at errors ...

### `OOMkill`

#### noctalia

##### reload

Need start only inside pure terminal not in `tmux`

```sh
pkill "noctalia"
niri msg action spawn -- noctalia
```

##### sound

```sh
enable_power_sounds = true   # sound on charger connect/disconnect
```

Find what

```sh
while true; do pactl list sink-inputs | grep -E 'application.name|application.process.binary|media.name'; sleep 0.2; done
```

### sudo password

Fix line

```sh
sudo vim /etc/security/faillock.conf
```

```text
deny = 8
```

Restart

```sh
faillock --user anton --reset
```

Optional

```sh
systemctl --user reset-failed
```

### `ssh` known hosts

Remove old key

Example

```sh
ssh-keygen -R "[cachyos.local]:2222"
```
