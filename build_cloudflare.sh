#!/usr/bin/env bash
# Cloudflare only. Before LAUNCH_TIME.txt the Worker serves the countdown for every
# page; after it, the main site at the same address. No rebuild needed at launch.
set -e
LAUNCH_UTC=$(tr -d ' \r\n' < LAUNCH_TIME.txt)
at=$(date -u -d "$LAUNCH_UTC" +%s)
label="$(TZ=Asia/Kolkata date -d "$LAUNCH_UTC" '+%-d %B %Y, %-I:%M %p') IST"
if [ -n "$FORCE_LIVE" ]; then at=0; fi   # emergency: open the main site now

rm -rf _site _cf
mkdir -p _site _cf
cp index.html robots.txt sitemap.xml _site/
cp -r img _site/img
sed -e "s/Date.UTC(2027,0,1,12,30,0)/$((at*1000))/" \
    -e "s/LAUNCH_TIME_LABEL/$label/" \
    -e "s|^function openSite().*|function openSite(){location.replace('/')}|" \
    coming-soon.html > _site/countdown.html

cat > _cf/worker.js <<JS
const LAUNCH = $((at*1000));
const OPEN = ['/img/logo.webp', '/img/logo.jpg', '/img/og.jpg'];
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    if (Date.now() < LAUNCH) {
      if (OPEN.includes(path)) return env.ASSETS.fetch(request);
      if (path === '/robots.txt') return new Response('User-agent: *\\nDisallow: /\\n');
      if (path !== '/') return Response.redirect(url.origin + '/', 302);
      const page = await env.ASSETS.fetch(new URL('/countdown', url));
      return new Response(page.body, {
        headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store' }
      });
    }
    if (['/main', '/main.html', '/countdown', '/countdown.html'].includes(path)) {
      return Response.redirect(url.origin + '/', 302);
    }
    return env.ASSETS.fetch(request);
  }
};
JS

cat > _cf/wrangler.jsonc <<'JSON'
{
  "main": "worker.js",
  "compatibility_date": "2026-12-31",
  "assets": { "directory": "../_site", "binding": "ASSETS", "run_worker_first": true }
}
JSON
echo "Built. Main site opens at: $label"
