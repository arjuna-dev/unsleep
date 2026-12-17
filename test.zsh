#!/bin/zsh -f
set -e
cd "${0:A:h}"
source ./unsleep
set -e
zsh -n ./unsleep
check() {
  local expected=$1 seconds
  shift
  duration "$@"
  [[ $seconds == $expected ]]
}
check 28800
check 10800 3
check 12600 3.5
check 1800 .5
check 0 0
check 0 off
check 86400 24
check 90000 -force 25
check 91800 -f 25.5
for value in -1 abc 24.01 25 1.2.3 '' -f; do
  if duration "$value" 2>/dev/null; then exit 1; fi
done
if duration -f 24 || duration 1 2; then exit 1; fi
./unsleep -h | grep -q 'Usage'
job 1 2 501 | plutil -lint -
# Run the actual worker with harmless replacements for system changes.
worker=$(job 1 2 501 | sed -n '/^zmodload/,/^exit 0/p' | sed 's|/usr/bin/pmset|echo|g;s|/bin/rm|echo|g')
now=$(date +%s)
result=$(zsh -fc "$worker" unsleep $((now+2)) $((now+3600)) 501)
[[ $result == $'-a disablesleep 1\n-a disablesleep 0\n-f /Library/LaunchDaemons/local.unsleep.timer.plist' ]]
print 'Tests passed'

(
  file=$(mktemp)
  trap 'rm -f "$file"' EXIT
  pmset() { print "SleepDisabled $disabled_fixture" }
  launchctl() { return 0 }
  disabled_fixture=0
  [[ $(show_status "$file" test) == 'Unsleep is off.'* ]]
  disabled_fixture=1
  [[ $(show_status "$file.absent" test) == *'No Unsleep timer is set.' ]]
  zmodload zsh/datetime
  job $((EPOCHSECONDS+91815)) 1 501 > "$file"
  [[ $(show_status "$file" test) == 'Unsleep is running. 25h 30m '* ]]
  job 1 2 501 > "$file"
  [[ $(show_status "$file" test) == 'Timer expired.'* ]]
)
print 'Status tests passed'
