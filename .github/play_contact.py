#!/usr/bin/env python3
"""Play public contact: email + website only, NO public phone.

Modes: inspect | apply. Apply removes contactPhone, sets
info@roidnet.com + https://roidnet.com/, commits with
changesNotSentForReview=true only (never auto-sends for review),
then read-backs in a fresh edit. Muhammad 2026-12-15: the Turkish
number must not be shown publicly; Apple review contact is separate.
Verified 2026-12-15 (run 49637736049): Play rejects
changesNotSentForReview for this app ('Changes are sent for review
automatically'), so apply fails without sending; the removal is
integrated into play_production's single commit instead.
"""
import json, sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession

MODE = sys.argv[1] if len(sys.argv) > 1 else 'inspect'
PKG = 'com.roidnet.mealplan.grocerylist'
c = service_account.Credentials.from_service_account_file(
    'play-sa.json', scopes=['https://www.googleapis.com/auth/androidpublisher'])
s = AuthorizedSession(c)
B = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'

def read_details(tag):
    e = s.post(B + '/edits', json={}); print(tag, 'EDIT', e.status_code)
    e.raise_for_status(); eid = e.json()['id']
    d = s.get(f'{B}/edits/{eid}/details')
    print(tag, 'DETAILS', d.status_code, json.dumps(d.json()) if d.ok else d.text[:500])
    return eid, (d.json() if d.ok else {})

eid, details = read_details('BEFORE')
if MODE != 'apply':
    s.delete(f'{B}/edits/{eid}'); print('RESULT inspect'); sys.exit(0)
details['contactEmail'] = 'info@roidnet.com'
details['contactWebsite'] = 'https://roidnet.com/'
details.pop('contactPhone', None)
details['defaultLanguage'] = details.get('defaultLanguage') or 'en-US'
r = s.put(f'{B}/edits/{eid}/details', json=details)
print('DETAILS_PUT', r.status_code, r.text[:500])
if not r.ok:
    sys.exit(1)
r = s.post(f'{B}/edits/{eid}:commit', params={'changesNotSentForReview': 'true'})
print('COMMIT_NOT_SENT', r.status_code, r.text[:1000])
if not r.ok:
    print('RESULT commit_failed_no_autosend_fallback'); sys.exit(1)
eid2, after = read_details('AFTER')
s.delete(f'{B}/edits/{eid2}')
ok = ('contactPhone' not in after and after.get('contactEmail') == 'info@roidnet.com'
      and after.get('contactWebsite') == 'https://roidnet.com/')
print('RESULT', 'phone_removed_verified' if ok else 'verify_failed')
sys.exit(0 if ok else 1)
