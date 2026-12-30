#!/usr/bin/env bash
# Builds _site/. Before launch: only the countdown page. After launch: the full website.
set -e
LAUNCH_UTC="2027-01-01T12:30:00Z"   # 6:00 PM IST on 1 Jan 2027
now=$(date -u +%s); at=$(date -u -d "$LAUNCH_UTC" +%s)
rm -rf _site; mkdir -p _site/img
if [ -n "$FORCE_LIVE" ] || [ "$now" -ge "$at" ]; then
  echo "LIVE: deploying full website"
  cp index.html robots.txt sitemap.xml _site/ ; touch _site/.nojekyll ; cp -r img/. _site/img/
else
  echo "BEFORE LAUNCH: deploying countdown page only"
  cp coming-soon.html _site/index.html; touch _site/.nojekyll
  cp img/logo.webp img/logo.jpg img/og.jpg _site/img/
  printf 'User-agent: *\nDisallow: /\n' > _site/robots.txt
fi
