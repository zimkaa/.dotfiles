# Info

## create service

```sh
mkdir -p ~/.config/systemd/user
cat << 'EOF' > ~/.config/systemd/user/ssh-tunnel@.service
[Unit]
Description=SOCKS5 SSH Tunnel to %i
After=network-online.target

[Service]
ExecStart=/usr/bin/ssh -N -D 127.0.0.1:1080 -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes %i
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
EOF
```

```sh
systemctl --user daemon-reload
```

```sh
ssh-tunnel@infra
```

## shell

```sh
# Включить туннель к указанному хосту и открыть браузер
tunnel-on() {
    local target="${1}"
 
    # Останавливаем все предыдущие экземпляры ssh-tunnel@*, чтобы освободить порт 1080
    systemctl --user stop 'ssh-tunnel@*' 2>/dev/null
 
    # Запускаем туннель к выбранному серверу
    systemctl --user start "ssh-tunnel@${target}"
    echo "Туннель запущен через сервер: ${target} (127.0.0.1:1080)"
 
    nohup google-chrome-stable \
        --user-data-dir="$HOME/.config/chrome-tunnel-proxy" \
        --proxy-server="socks5://127.0.0.1:1080" \
        --host-resolver-rules="MAP * ~NOTFOUND , EXCLUDE 127.0.0.1" \
        >/dev/null 2>&1 &!
}

# Выключить любой активный туннель
tunnel-off() {
    systemctl --user stop 'ssh-tunnel@*'
    echo "Все туннели остановлены"
}

# Показать, какой именно сервер сейчас активен, и проверить внешний IP
tunnel-status() {
    local active_unit
    active_unit=$(systemctl --user list-units --type=service --state=running 'ssh-tunnel@*' --no-legend | awk '{print $1}')

    if [ -n "$active_unit" ]; then
        echo "Активный юнит: $active_unit"
        echo -n "Внешний IP: "
        curl -s --max-time 4 --proxy socks5h://127.0.0.1:1080 https://ifconfig.me && echo "" || echo "Ошибка соединения"
    else
        echo "Туннель выключен"
    fi
}
```
