#!/usr/bin/env bash
# Repro harness cho bug scrollback render (Keego fork).
# Sinh output "nặng" giống TUI session dài: màu, wide-char (CJK/emoji),
# cursor-move, reflow, redraw — để ép corruption tích luỹ nhanh hơn claude thật.
# Chạy script này TRONG 1 pane herdr, để nó chạy 1-2 phút, rồi scroll ngược lên.
set -u
ROWS=${1:-2000}   # số "khối" output
i=0
emojis=("🚀" "✅" "🔥" "⚠️" "🇻🇳" "👨‍👩‍👧‍👦" "字" "한" "あ")
while [ "$i" -lt "$ROWS" ]; do
  c=$((31 + RANDOM % 7))
  e=${emojis[$((RANDOM % ${#emojis[@]}))]}
  # dòng có ANSI màu + wide char + độ dài lệch để ép reflow khi resize
  printf "\033[%dm[%05d]\033[0m %s mixed CJK 测试文本 %s width-edge테스트 line-%d end\n" \
    "$c" "$i" "$e" "$e" "$i"
  # thi thoảng vẽ lại 1 cụm (cursor up + overwrite) giống spinner/live UI
  if [ $((i % 17)) -eq 0 ]; then
    printf "\033[2K\rprogress %d%% \033[33m████\033[0m\n" $(( (i*100/ROWS) ))
  fi
  i=$((i + 1))
  # nhịp nhẹ để giống stream thật, không flush 1 phát
  [ $((i % 50)) -eq 0 ] && sleep 0.02
done
echo "=== DONE: giờ scroll ngược lên xem corruption ==="
