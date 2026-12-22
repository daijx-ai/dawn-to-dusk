#!/bin/zsh -f
# Launch the public Mac build with a disposable, synthetic agenda.
set -eu
export PATH=/usr/bin:/bin
export TZ=Asia/Shanghai
archive="${0:A:h}/Dawn-to-Dusk-1.3.1.zip"
if [[ ! -f "$archive" ]]; then
  print -u2 '请把 Dawn-to-Dusk-1.3.1.zip 放到 Try.command 旁边，不用解压。'
  print -u2 'Put Dawn-to-Dusk-1.3.1.zip next to Try.command. Leave it zipped.'
  exit 1
fi
work=$(mktemp -d /private/tmp/ChaoxiTrial.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
cp "$archive" "$work/app.zip"
digest=$(shasum -a 256 < "$work/app.zip")
if [[ ${digest%% *} != 4689efcd415f72a3e35c0ddd924e45a95a4db193b4ddb882c938754ca7bcbbfb ]]; then
  print -u2 '文件与朝夕 1.3.1 发布包不符，未启动。 / Unexpected archive. Download the original v1.3.1 release.'
  exit 1
fi
ditto -x -k "$work/app.zip" "$work"
codesign --verify --deep --strict "$work/朝夕.app"
mkdir "$work/data"
# Swift Codable stores Date as seconds since 2001-01-01 UTC.
today=$(( $(date -v0H -v0M -v0S +%s) - 978307200 ))
language=zh-Hans
studio=确认录音棚
record=录播客
mic=检查麦克风
if [[ ${1:-} == --en ]]; then
  language=en
  studio='Confirm the studio booking'
  record='Record the podcast'
  mic='Check the microphone'
fi
cat > "$work/data/agenda.json" <<JSON
{"version":1,"settings":{"languageCode":"$language","compact":false,"floating":true,"leadMinutes":10,"notifications":false,"showCompleted":true,"sound":false,"theme":"light"},
 "items":[
  {"id":"$(uuidgen)","title":"$studio","date":$(( today - 86400 )),"timeMinutes":540,"durationMinutes":0,"category":"工作","note":"","isTentative":false,"reminderEnabled":false,"repeatRule":"none","completedDays":[],"snoozes":{}},
  {"id":"$(uuidgen)","title":"$record","date":$today,"timeMinutes":900,"durationMinutes":30,"category":"工作","note":"","isTentative":false,"reminderEnabled":false,"repeatRule":"none","completedDays":[],"snoozes":{}},
  {"id":"$(uuidgen)","title":"$mic","date":$today,"durationMinutes":0,"category":"工作","note":"","isTentative":false,"reminderEnabled":false,"repeatRule":"none","completedDays":[],"snoozes":{},"checklistState":"pending"}
 ]}
JSON
print '这是朝夕的临时示例，退出即清除。若已有朝夕在运行，不会打开第二个窗口。'
print 'Temporary schedule. Quit to discard changes. Only one Dawn to Dusk window can run at a time.'
"$work/朝夕.app/Contents/MacOS/Chaoxi" --qa --data-dir "$work/data"
