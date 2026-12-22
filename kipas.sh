#!/bin/bash
ON=60000    # nyala pada 60°C
OFF=50000   # mati pada 50°C
G=/sys/class/gpio

# cari nomor GPIOAO_4 otomatis, supaya tahan ganti kernel
base=
for c in $G/gpiochip*; do
  [ "$(cat $c/label)" = "aobus-banks" ] && base=$(cat $c/base)
done
[ -n "$base" ] || { echo "aobus-banks tidak ditemukan"; exit 1; }
PIN=$((base+4))

[ -d $G/gpio$PIN ] || echo $PIN > $G/export
echo high > $G/gpio$PIN/direction
trap 'echo 1 > $G/gpio$PIN/value' EXIT   # script berhenti = kipas nyala
trap 'exit 0' TERM INT

state=1
while true; do
  t=$(cat /sys/class/thermal/thermal_zone0/temp) || exit 1
  new=$state
  (( t >= ON )) && new=1
  (( t <= OFF )) && new=0
  if (( new != state )); then
    state=$new
    echo $state > $G/gpio$PIN/value
    echo "suhu $((t/1000))C, kipas=$state"
  fi
  sleep 10
done
