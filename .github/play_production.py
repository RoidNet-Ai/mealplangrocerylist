#!/usr/bin/env python3
"""Upload AAB and create the Play production release, sending for review.
Coordinator dispatches only after APK/emulator approval."""
import glob, os, sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
PKG = 'com.roidnet.mealplan.grocerylist'
CODE = int(sys.argv[1]); NAME = sys.argv[2]
c = service_account.Credentials.from_service_account_file(
    'play-sa.json', scopes=['https://www.googleapis.com/auth/androidpublisher'])
s = AuthorizedSession(c)
B = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'
e = s.post(B + '/edits', json={}); print('EDIT', e.status_code, e.text[:200] if not e.ok else '')
eid = e.json()['id']
# Public contact in the same edit/commit: email + website only, no
# public phone (Muhammad 2026-12-15). Play auto-sends details changes,
# so removing it here avoids a separate review send before production.
d = s.get(f'{B}/edits/{eid}/details')
details = d.json() if d.ok else {}
print('DETAILS before', details)
details['contactEmail'] = 'info@roidnet.com'
details['contactWebsite'] = 'https://roidnet.com/'
details.pop('contactPhone', None)
details['defaultLanguage'] = details.get('defaultLanguage') or 'en-US'
r = s.put(f'{B}/edits/{eid}/details', json=details)
print('DETAILS_PUT (phone removed)', r.status_code, r.text[:300])
if not r.ok:
    sys.exit(1)
# Listing text in the same edit/commit (descriptions carry no phone).
for code, folder in (('en-US', 'en-US'), ('ar', 'ar')):
    m = f'fastlane/metadata/android/{folder}'
    rd = lambda f: open(f'{m}/{f}').read().strip()
    body = {'language': code, 'title': rd('title.txt'),
            'shortDescription': rd('short_description.txt'),
            'fullDescription': rd('full_description.txt')}
    assert '+90' not in body['fullDescription'] and '+963' not in body['fullDescription']
    r = s.put(f'{B}/edits/{eid}/listings/{code}', json=body)
    print('LISTING', code, r.status_code, r.text[:300])
    if not r.ok:
        sys.exit(1)
aab = sorted(glob.glob('aab/*.aab'))[0]
print('AAB', aab, os.path.getsize(aab))
with open(aab, 'rb') as fh:
    r = s.post(f'https://androidpublisher.googleapis.com/upload/androidpublisher/v3'
               f'/applications/{PKG}/edits/{eid}/bundles',
               params={'uploadType': 'media'}, data=fh,
               headers={'Content-Type': 'application/octet-stream'})
print('BUNDLE UPLOAD', r.status_code, r.text[:500])
if not r.ok:
    # Bundle may already be uploaded from a previous edit; reuse it.
    bl = s.get(f'{B}/edits/{eid}/bundles')
    codes = [b.get('versionCode') for b in bl.json().get('bundles', [])]
    print('BUNDLES in edit', codes)
    if CODE not in codes:
        sys.exit(1)
FALLBACK_NOTES = {
    'en-US': 'Meal Planner & Grocery List: plan the week\'s dinners and shop from one grocery list.',
    'ar': 'خطة الوجبات وقائمة التسوق: خطّط عشاء الأسبوع وتسوّق من قائمة واحدة.',
}
notes = []
for lang, folder in (('en-US', 'en-US'), ('ar', 'ar')):
    path = f'fastlane/metadata/android/{folder}/changelogs/default.txt'
    text = open(path).read().strip() if os.path.exists(path) else FALLBACK_NOTES[lang]
    notes.append({'language': lang, 'text': text[:500]})
body = {'track': 'production', 'releases': [{
    'name': NAME, 'versionCodes': [str(CODE)], 'status': 'draft',  # draft app: Play rejects completed (run 48994815437)
    'releaseNotes': notes}]}
r = s.put(f'{B}/edits/{eid}/tracks/production', json=body)
print('TRACK production PUT', r.status_code, r.text[:800])
if not r.ok:
    sys.exit(1)
r = s.post(f'{B}/edits/{eid}:commit',
           params={'changesNotSentForReview': 'false'})
print('COMMIT (send for review)', r.status_code, r.text[:1000])
if not r.ok:
    sys.exit(1)
e = s.post(B + '/edits', json={}); eid = e.json()['id']
t = s.get(f'{B}/edits/{eid}/tracks')
for tr in t.json().get('tracks', []):
    print('TRACK', tr['track'],
          [(x.get('status'), x.get('versionCodes'), x.get('name'))
           for x in tr.get('releases', [])])
s.delete(f'{B}/edits/{eid}')
