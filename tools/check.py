#!/usr/bin/env python3
"""Check a synced tree without requiring a complete Android compile."""
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET
import re
import sys

here = Path(__file__).resolve().parents[1]
scx35 = Path('device/samsung/scx35-common')
subprocess.run([sys.executable, here / 'tools/import-hardware.py', '--check'], check=True)
vendor = Path('vendor/samsung/j3xlte/proprietary')
issues = []

def require(ok, message):
    if not ok:
        issues.append(message)

def git(path, *args):
    return subprocess.check_output(['git', '-C', str(path), *args], text=True).strip()

projects = ET.parse(here / 'j3xnlte.xml').findall('project')
device_path = Path('device/samsung/j3xnlte')
common_paths = {Path('device/samsung') / name for name in
                ('scx30g-common', 'scx35-common', 'sprd-common')}
paths = {Path(project.get('path')) for project in projects}
require(len(paths) == len(projects), 'Duplicate project path')
require(common_paths | {device_path, Path('vendor/sprd')} <= paths, 'Incomplete device manifest')
for project in projects:
    path = Path(project.get('path'))
    rev = project.get('revision')
    if not path.is_dir():
        issues.append(f'Missing checkout {path}')
        continue
    if path == device_path:
        require(path.resolve() == here, 'Run the checker from the synced Android root')
        continue
    require(git(path, 'rev-parse', 'HEAD') == rev, f'Revision mismatch in {path}')
    if path in common_paths:
        require(not git(path, 'diff', '--name-only', 'HEAD'), f'Local changes in {path}')
    if path == Path('vendor/sprd'):
        composer = 'modules/libgpu/composer/Android.mk'
        require(git(path, 'hash-object', composer) == '1c14667063388fb052dde2a63820ab42f9dc6668',
                'SPRD composer does not match the pre-18921ed version')
        require(git(path, 'diff', '--name-only', 'HEAD') in ('', composer),
                'Unexpected changes in vendor/sprd')

for folder in [here / 'overlay', here / 'hardware/overlay', scx35 / 'overlay', scx35 / 'overlay-lineage']:
    for xml in folder.rglob('*.xml'):
        ET.parse(xml)
for xml in (here / 'manifest.xml', here / 'hardware/configs/media/media_profiles.xml',
            scx35 / 'configs/media/media_codecs.xml'):
    ET.parse(xml)
fstab = (here / 'rootdir/fstab.sc8830').read_text()
require('sprd-sdhci' not in fstab and '/sdio_emmc/' in fstab, 'Wrong storage controller')
require('persist.modem.l.enable=1' in (here / 'system.prop').read_text(), 'LTE is not enabled')
require(not Path('device/samsung/sharkls-common').exists(),
        'Old common checkout defines conflicting modules. Use a dedicated checkout.')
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
subprocess.run([here / 'tools/patches.sh', '--verify'], check=True)
print(f'Checked {len(projects) - 1} dependencies, init files, XML, recovery mapping and blob inventory')
subprocess.run(['make', '-f', str(here / 'tools/product.mk'), 'check'], check=True)
subprocess.run(['make', '-f', str(here / 'tools/modules.mk'), 'check'], check=True)
