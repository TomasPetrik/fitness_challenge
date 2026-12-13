#!/usr/bin/env bash
# Builds localized timer cue WAVs (22050 Hz mono s16) for the mobile app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/apps/mobile/assets/cues"
RATE="${CUE_SPEECH_RATE:-200}"

gen_lang() {
  local lang="$1"
  local voice="$2"
  local dir="$OUT/$lang"
  mkdir -p "$dir"

  while IFS=$'\t' read -r file text; do
    [[ -z "$file" ]] && continue
    local aiff="$dir/.$file.aiff"
    say -v "$voice" -r "$RATE" "$text" -o "$aiff"
    ffmpeg -y -hide_banner -loglevel error -i "$aiff" -ac 1 -ar 22050 -c:a pcm_s16le "$dir/$file"
    rm -f "$aiff"
  done
}

gen_lang sk Laura <<'EOF'
one.wav	jeden
two.wav	dva
three.wav	tri
four.wav	štyri
five.wav	päť
six.wav	šesť
seven.wav	sedem
eight.wav	osem
nine.wav	deväť
ten.wav	desať
go.wav	štart
sprint.wav	sprint
easy.wav	ľahko
cooldown.wav	zchladenie
relax.wav	oddych
halfway.wav	polovica
finish.wav	hotovo
EOF

gen_lang ru Milena <<'EOF'
one.wav	один
two.wav	два
three.wav	три
four.wav	четыре
five.wav	пять
six.wav	шесть
seven.wav	семь
eight.wav	восемь
nine.wav	девять
ten.wav	десять
go.wav	старт
sprint.wav	спринт
easy.wav	легче
cooldown.wav	заминка
relax.wav	отдых
halfway.wav	половина
finish.wav	финиш
EOF

gen_lang ar Majed <<'EOF'
one.wav	واحد
two.wav	اثنان
three.wav	ثلاثة
four.wav	أربعة
five.wav	خمسة
six.wav	ستة
seven.wav	سبعة
eight.wav	ثمانية
nine.wav	تسعة
ten.wav	عشرة
go.wav	انطلق
sprint.wav	سبرنت
easy.wav	خفيف
cooldown.wav	تهدئة
relax.wav	استرخ
halfway.wav	نصف
finish.wav	انتهى
EOF

echo "Generated cues in $OUT/{sk,ru,ar}"