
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

# 3. XBPS: нет аналога глобального pacman PostTransaction hook
# После обновления alsa-ucm-conf повторно запустить этот скрипт
echo "XBPS: автоматический post-transaction hook не настроен"

# 4. Перезапуск звукового стека и проверка
pkill -x pipewire-pulse 2>/dev/null || true
pkill -x wireplumber 2>/dev/null || true
pkill -x pipewire 2>/dev/null || true

sleep 1

pipewire >/dev/null 2>&1 &
sleep 1

if ! pgrep -x wireplumber >/dev/null 2>&1; then
  wireplumber >/dev/null 2>&1 &
fi

if ! pgrep -x pipewire-pulse >/dev/null 2>&1; then
  pipewire-pulse >/dev/null 2>&1 &
fi

sleep 5
wpctl status | grep -A4 "Sources:"
