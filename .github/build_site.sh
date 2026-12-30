#!/usr/bin/env bash
# Build the countdown, a launch-day handoff, or the normal main website.
# LAUNCH_TIME.txt is UTC. The launch-day handoff stays up for 24 hours.
set -e
LAUNCH_UTC=$(tr -d ' \r\n' < LAUNCH_TIME.txt)
now=$(date -u +%s)
at=$(date -u -d "$LAUNCH_UTC" +%s)
launch_end=$((at + 86400))
launch_label=$(TZ=Asia/Kolkata date -d "$LAUNCH_UTC" '+%-d %B %Y, %-I:%M %p')
launch_label="$launch_label IST"
echo "Now (UTC): $(date -u +%FT%TZ)  Launch (UTC): $LAUNCH_UTC"
rm -rf _site
mkdir -p _site/img
render_countdown() {
  sed -e "s/Date.UTC(2027,0,1,12,30,0)/$((at*1000))/" \
      -e "s/LAUNCH_TIME_LABEL/$launch_label/" coming-soon.html > _site/index.html
  touch _site/.nojekyll
}
copy_main() {
  cp index.html robots.txt sitemap.xml _site/
  touch _site/.nojekyll
  cp -r img/. _site/img/
}
if [ -n "$FORCE_LIVE" ]; then
  echo "LIVE: publishing the main website"
  copy_main
elif [ "$now" -lt "$at" ]; then
  echo "BEFORE LAUNCH: publishing the countdown"; cp index.html _site/main.html; cp -r img/. _site/img/; cp img/logo.webp img/logo.jpg img/og.jpg _site/img/
  render_countdown
  
  printf 'User-agent: *\nDisallow: /\n' > _site/robots.txt
elif [ "$now" -lt "$launch_end" ]; then
  echo "LAUNCH DAY: showing the five-second handoff for 24 hours"
  render_countdown
  cp index.html _site/main.html
  cp robots.txt sitemap.xml _site/
  cp -r img/. _site/img/
else
  echo "AFTER LAUNCH DAY: publishing the main website at the root"
  copy_main
fi
