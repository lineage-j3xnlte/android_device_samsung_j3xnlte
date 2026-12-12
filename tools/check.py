#!/usr/bin/env python3
"""Check a synced tree without requiring a complete Android compile."""
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET
import re
import sys

here = Path(__file__).resolve().parents[1]
common = Path('device/samsung/sharkls-common')
vendor = Path('vendor/samsung/j3xlte/proprietary')
issues = []

def require(ok, message):
    if not ok:
        issues.append(message)

def git(path, *args):
    return subprocess.check_output(['git', '-C', str(path), *args], text=True).strip()

projects = ET.parse(here / 'j3xnlte.xml').findall('project')
for project in projects:
    path = Path(project.get('path'))
    rev = project.get('revision')
    if not path.is_dir():
        issues.append(f'Missing checkout {path}')
        continue
    if path == Path('vendor/sprd'):
        # Also accept an actual revert commit with the same tree.
        require(not git(path, 'diff', '--cached', '--name-only', rev),
                'SPRD index does not match the pre-18921ed tree')
        require(not git(path, 'diff', '--name-only'), 'Unstaged SPRD changes')
    else:
        require(git(path, 'rev-parse', 'HEAD') == rev, f'Revision mismatch in {path}')

for group in ('init', 'rootdir'):
    folder = common / group
    for name in re.findall(r'^LOCAL_SRC_FILES\s*:=\s*(\S+)', (folder / 'Android.mk').read_text(), re.M):
        require((folder / name).is_file(), f'Missing {folder / name}')
for name in ('manifest.xml', 'configs/media/media_codecs.xml', 'configs/media/media_profiles.xml'):
    ET.parse(common / name)
fstab = (common / 'recovery/recovery.fstab').read_text()
for partition, mount in [('SYSTEM','system'),('KERNEL','boot'),('RECOVERY','recovery'),('userdata','data')]:
    require(re.search(r'/by-name/' + partition + r'\s+/' + mount + r'\s', fstab),
            f'Check recovery mapping for {mount}')
for line in (here / 'proprietary-files.txt').read_text().splitlines():
    name = line.strip()
    if not name or name.startswith('#'):
        continue
    candidates = [vendor / name, vendor / 'vendor' / name, Path('vendor/samsung/j3xnlte/proprietary') / name]
    if not any(item.is_file() for item in candidates):
        if name in ('bin/calibration_init', 'firmware/libpn548ad_fw.so'):
            print('Missing FN extra:', name)
        else:
            issues.append('Missing blob ' + name)
if issues:
    sys.exit('\n'.join(issues))
print(f'Checked {len(projects)} dependencies, init files, XML, recovery mapping and blob inventory')
subprocess.run(['make', '-f', str(here / 'tools/product.mk'), 'check'], check=True)
