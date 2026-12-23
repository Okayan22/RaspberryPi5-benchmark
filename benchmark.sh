#!/bin/bash

# Ctrl+Cや終了時に負荷プロセスを止める安全装置
cleanup() {
  echo ""
  echo "負荷を停止しています..."
  killall yes 2>/dev/null
  echo "完了しました！現在の温度: $(($(cat /sys/class/thermal/thermal_zone0/temp)/1000))℃"
  exit 0
}
trap cleanup INT TERM EXIT

echo "=== Raspberry Pi 5 負荷＆ファン動作テスト ==="
echo "停止したい場合は Ctrl+C を押してください（最大60秒で自動終了します）"
echo "---------------------------------------------"

# 4コア分の負荷をかける
for i in {1..4}; do
  yes > /dev/null &
done

# 3秒ごとに20回（計60秒）モニタリング
for i in $(seq 1 20); do
  TEMP=$(($(cat /sys/class/thermal/thermal_zone0/temp)/1000))
  RPM=$(cat /sys/devices/platform/cooling_fan/hwmon/*/fan1_input 2>/dev/null)
  STATE=$(cat /sys/class/thermal/cooling_device1/cur_state 2>/dev/null)

  printf "[%2d/20] 温度: %2d℃ | 回転数: %4s RPM | 制御レベル: %s/4\n" "$i" "$TEMP" "${RPM:-0}" "${STATE:-0}"
  sleep 3
done
