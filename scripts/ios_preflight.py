"""Inspect the built release, with no Apple account, signing or upload."""
import csv
import hashlib
import plistlib
from pathlib import Path

root = Path(__file__).resolve().parents[1]
app = root/'xiaoya_l0'
bundle = app/'build/ios/iphoneos/Runner.app'
assets = bundle/'Frameworks/App.framework/flutter_assets/assets'


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def plist(path):
    return plistlib.loads(path.read_bytes())


info = plist(bundle/'Info.plist')
require(info.get('ITSAppUsesNonExemptEncryption') is False, 'Recheck encryption declaration')
require(info.get('NSMicrophoneUsageDescription'), 'Missing microphone purpose')
require(plist(bundle/'PrivacyInfo.xcprivacy') == plist(app/'ios/Runner/PrivacyInfo.xcprivacy'), 'Manifest mismatch')
for path in bundle.rglob('PrivacyInfo.xcprivacy'):
    plist(path)
require((assets/'privacy.txt').read_bytes()==(app/'assets/privacy.txt').read_bytes(),'Privacy text mismatch')
require(not any('canpics' in str(p).lower() or p.suffix in ('.dat','.m4a','.env') for p in bundle.rglob('*') if p != bundle/'Frameworks/Flutter.framework/icudtl.dat'), 'Unexpected private file')
rows=[]
for file in sorted(assets.rglob('*')):
    if not file.is_file() or file.suffix in ('.json','.txt'):
        continue
    name=file.relative_to(assets.parent)
    require(file.read_bytes()==(app/name).read_bytes(),f'Stale build: {name}')
    rows.append((str(name),hashlib.sha256(file.read_bytes()).hexdigest()))
out=app/'build/release_inventory.csv'
with out.open('w',newline='') as f:
    writer=csv.writer(f)
    writer.writerow(['asset','sha256'])
    writer.writerows(rows)
print('Bundle checks passed.',len(rows),'media files. Inventory:',out)
