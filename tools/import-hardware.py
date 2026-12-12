#!/usr/bin/env python3
"""Materialize only hash-pinned hardware inputs. No donor checkout enters Android."""
from pathlib import Path
import argparse
import hashlib
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
REV = "43ac7d5b40d9c6f639846a02f4cebd452ab82972"
URL = "https://github.com/djeman/android_device_samsung_sharkls-common.git"
DEST = ROOT / "hardware"


def inventory():
    for line in (ROOT / 'hardware-files.sha256').read_text().splitlines():
        digest, name = line.split('  ', 1)
        path = Path(name)
        if path.is_absolute() or '..' in path.parts or path.suffix in ('.mk', '.bp', '.sh'):
            raise SystemExit('Unexpected input ' + name)
        yield digest, name


def verify():
    keep = set()
    for digest, name in inventory():
        path = DEST / name
        keep.add(path)
        if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise SystemExit('Missing or changed hardware file: ' + name)
    for path in DEST.rglob('*'):
        if path.is_symlink() or (path.is_file() and path not in keep):
            raise SystemExit('Unexpected hardware file: ' + str(path))
    print('Verified', len(keep), 'J3 hardware files')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='Verify existing files offline')
    parser.add_argument('--from-git', type=Path, help='Use an existing donor Git repository')
    args = parser.parse_args()
    if args.check or DEST.exists():
        verify()
        return
    with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
        repo = args.from_git
        if not repo:
            repo = Path(tmp) / 'source.git'
            subprocess.run(['git', 'init', '--bare', '-q', repo], check=True)
            subprocess.run(['git', '-C', repo, 'fetch', '--depth=1', '--no-tags', URL, REV], check=True)
        stage = Path(tmp) / 'files'
        for digest, name in inventory():
            data = subprocess.check_output(['git', '-C', repo, 'cat-file', 'blob', REV + ':' + name])
            if hashlib.sha256(data).hexdigest() != digest:
                raise SystemExit('Hash mismatch: ' + name)
            path = stage / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        stage.rename(DEST)
    verify()


if __name__ == '__main__':
    main()
