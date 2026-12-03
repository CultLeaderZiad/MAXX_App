#!/usr/bin/env bash
# Checks every external link in the demo content.
#  - https URLs in lib/core/data/demo_seed.dart must answer HTTP 200
#    (after redirects) to a normal browser user agent.
#  - YouTube ids (seed + lib/features/exercise/domain/youtube_catalog.dart)
#    must resolve through YouTube oEmbed, which fails for deleted, private
#    and non-embeddable videos.
# Needs network, so it is not part of CI. Run it before changing content:
#   tool/verify_links.sh
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import json, re, sys, urllib.request

seed = open('lib/core/data/demo_seed.dart').read()
catalog = open('lib/features/exercise/domain/youtube_catalog.dart').read()
urls = sorted(set(re.findall(r"'(https://[^']+)'", seed)))
ids = set(re.findall(r"youtube_id': '([A-Za-z0-9_-]{11})'", seed))
ids |= set(re.findall(r"'([A-Za-z0-9_-]{11})'", catalog.split('};')[0]))
agent = {'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) MAXX link check'}
failed = 0

def fetch(url):
    request = urllib.request.Request(url, headers=agent)
    with urllib.request.urlopen(request, timeout=20) as response:
        return response.status, response.read()

for url in urls:
    try:
        status, _ = fetch(url)
    except Exception as error:  # noqa: BLE001
        status = getattr(error, 'code', str(error))
    ok = status == 200
    failed += not ok
    print(('OK  ' if ok else 'FAIL'), status, url)

for vid in sorted(ids):
    oembed = ('https://www.youtube.com/oembed?format=json&url='
              'https://www.youtube.com/watch?v=' + vid)
    try:
        _, body = fetch(oembed)
        data = json.loads(body)
        print('OK   yt', vid, '|', data['title'][:60], '|', data['author_name'])
    except Exception as error:  # noqa: BLE001
        failed += 1
        print('FAIL yt', vid, getattr(error, 'code', error))

print(f'{len(urls)} urls, {len(ids)} videos, {failed} failed')
sys.exit(1 if failed else 0)
PY
