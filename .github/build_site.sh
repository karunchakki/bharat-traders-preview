#!/usr/bin/env bash
# Builds _site/. Before launch time: only the countdown page. From launch time: the full website.
# Launch time is read from LAUNCH_TIME.txt (UTC). 1 Jan 2027, 6:00 PM IST = 2027-01-01T12:30:00Z
set -e
LAUNCH_UTC=$(tr -d ' \r\n' < LAUNCH_TIME.txt)
now=$(date -u +%s); at=$(date -u -d "$LAUNCH_UTC" +%s)
echo "Now (UTC): $(date -u +%FT%TZ)  Launch (UTC): $LAUNCH_UTC"
rm -rf _site; mkdir -p _site/img
if [ -n "$FORCE_LIVE" ] || [ "$now" -ge "$at" ]; then
  echo "LIVE: deploying full website"
  cp index.html robots.txt sitemap.xml _site/ ; touch _site/.nojekyll ; cp -r img/. _site/img/
else
  echo "BEFORE LAUNCH: deploying countdown page only"
  sed "s/Date.UTC(2027,0,1,12,30,0)/$((at*1000))/" coming-soon.html > _site/index.html ; touch _site/.nojekyll
  cp img/logo.webp img/logo.jpg img/og.jpg _site/img/
  printf 'User-agent: *\nDisallow: /\n' > _site/robots.txt
fi
