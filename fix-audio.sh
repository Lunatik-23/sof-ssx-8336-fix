#!/usr/bin/env bash
# Фикс микрофона ES8336 (sof-essx8336): UCM HiFi падает на несуществующем контроле
set -e

UCM=/usr/share/alsa/ucm2/Intel/sof-essx8336/HiFi.conf

# 1. Закомментировать битый cset в UCM (повторный запуск безопасен)
if grep -qE '^[^#]*DAC Mono Mix Switch' "$UCM"; then
  sudo cp -n "$UCM" "$UCM.bak"
  sudo sed -i '/^[^#]*DAC Mono Mix Switch/s/^/#/' "$UCM"
  echo "UCM пропатчен"
else
  echo "UCM уже пропатчен"
fi

# 2. WirePlumber: не усыплять аудио-ноды (против шипения/тишины после mute)
mkdir -p ~/.config/wireplumber/wireplumber.conf.d
cat > ~/.config/wireplumber/wireplumber.conf.d/51-disable-suspend.conf <<'CONF'
monitor.alsa.rules = [
  {
    matches = [ { node.name = "~alsa_input.*" }, { node.name = "~alsa_output.*" } ]
    actions = { update-props = { session.suspend-timeout-seconds = 0 } }
  }
]
CONF

# 3. Pacman-хук: повторять патч после каждого обновления alsa-ucm-conf
sudo mkdir -p /etc/pacman.d/hooks
sudo tee /etc/pacman.d/hooks/ucm-essx8336-fix.hook >/dev/null <<'HOOK'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = alsa-ucm-conf

[Action]
Description = Patching ES8336 UCM (DAC Mono Mix Switch)
When = PostTransaction
Exec = /usr/bin/sed -i '/^[^#]*DAC Mono Mix Switch/s/^/#/' /usr/share/alsa/ucm2/Intel/sof-essx8336/HiFi.conf
HOOK

# 4. Перезапуск звукового стека и проверка
systemctl --user restart wireplumber pipewire pipewire-pulse
sleep 5
wpctl status | grep -A4 "Sources:"
