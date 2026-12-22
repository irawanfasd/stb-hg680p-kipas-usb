#!/bin/bash
ON=60000      # nyala pada 60°C
OFF=50000     # mati pada 50°C
MULAI=6       # jadwal pertama (jam)
SELESAI=18    # jadwal terakhir (jam)
TIAP=3        # setiap berapa jam
LAMA=15       # lama nyala (menit)
G=/sys/class/gpio

base=
for c in $G/gpiochip*; do
  [ "$(cat $c/label)" = "aobus-banks" ] && base=$(cat $c/base)
done
[ -n "$base" ] || { echo "aobus-banks tidak ditemukan"; exit 1; }
PIN=$((base+4))

[ -d $G/gpio$PIN ] || echo $PIN > $G/export
echo high > $G/gpio$PIN/direction
trap 'echo 1 > $G/gpio$PIN/value' EXIT
trap 'exit 0' TERM INT

panas=0
state=1
while true; do
  t=$(cat /sys/class/thermal/thermal_zone0/temp) || exit 1
  (( t >= ON )) && panas=1
  (( t <= OFF )) && panas=0

  h=$(date +%-H); m=$(date +%-M)
  jadwal=0
  (( h >= MULAI && h <= SELESAI && (h-MULAI) % TIAP == 0 && m < LAMA )) && jadwal=1

  new=$(( panas || jadwal ))
  if (( new != state )); then
    state=$new
    echo $state > $G/gpio$PIN/value
    echo "suhu $((t/1000))C, panas=$panas jadwal=$jadwal kipas=$state"
  fi
  sleep 10
done
