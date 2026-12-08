#!/usr/bin/env python3
"""Remove idle Godot build caches and Chrome test profiles from Foxtrot scratch directories."""

import argparse
import os
from pathlib import Path
import pwd
import re
import shutil
import stat
import subprocess
import time


TMP = Path('/private/tmp')
PROJECT_PREFIXES = ('foxtrot-', 'sinaps-', 'foxtrot_', 'sinaps_', 'first-bites-', 'the-key-')
GODOT_CACHE_DIRS = {'macos', 'imported', 'shader_cache', 'exported'}
CHROME_PROFILE = re.compile(r'chrome-(?:[0-9]+|test-profile)')
MINIMUM_AGE = 2 * 60 * 60
GIB = 1024 ** 3


def walk_error(error):
    raise error


def open_tmp_roots():
    result = subprocess.run(
        ['/usr/sbin/lsof', '-nP', '-a', '-u', pwd.getpwuid(os.getuid()).pw_name, '-F0n'],
        check=True, capture_output=True,
    )
    roots = set()
    if not result.stdout.startswith(b'p') or b'WARNING' in result.stderr:
        raise RuntimeError('Could not reliably check open files')
    for field in result.stdout.split(b'\0'):
        field = field.lstrip(b'\n')
        for prefix in (b'n/private/tmp/', b'n/tmp/'):
            if field.startswith(prefix):
                roots.add(os.fsdecode(field[len(prefix):].split(b'/', 1)[0]))
    return roots


def cache_candidates(root):
    for directory, children, _ in os.walk(root, onerror=walk_error):
        path = Path(directory)
        if path.name == '.godot':
            if (path.parent / 'project.godot').is_file():
                for child in sorted(GODOT_CACHE_DIRS.intersection(children)):
                    yield path / child
            children.clear()
        elif CHROME_PROFILE.fullmatch(path.name) and (path / 'Local State').is_file():
            if (path / 'Default').is_dir():
                yield path
            children.clear()
        else:
            children[:] = [name for name in children if name != '.git']


def stale_size(path, cutoff):
    total = 0
    pending = [path]
    while pending:
        entry = pending.pop()
        info = entry.lstat()
        if info.st_uid != os.getuid() or max(info.st_mtime, info.st_ctime) > cutoff:
            return None
        total += info.st_blocks * 512
        if stat.S_ISDIR(info.st_mode):
            pending.extend(entry.iterdir())
        elif not (stat.S_ISREG(info.st_mode) or stat.S_ISLNK(info.st_mode)):
            return None
    return total


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true', help='Remove candidates. The default previews them.')
    args = parser.parse_args()
    cutoff = time.time() - MINIMUM_AGE
    candidates = []
    active = open_tmp_roots()
    for root in sorted(TMP.iterdir()):
        if not root.name.startswith(PROJECT_PREFIXES) or root.name in active:
            continue
        try:
            info = root.lstat()
            if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid():
                continue
            for path in cache_candidates(root):
                if path.is_symlink() or path.resolve() != path:
                    continue
                size = stale_size(path, cutoff)
                if size is not None:
                    candidates.append((root.name, path))
        except FileNotFoundError:
            continue

    active = open_tmp_roots()
    count = total = 0
    for root_name, path in candidates:
        if root_name in active:
            continue
        try:
            if path.resolve(strict=True) != path:
                continue
            size = stale_size(path, cutoff)
            if size is None:
                continue
            if args.apply:
                shutil.rmtree(path)
        except FileNotFoundError:
            continue
        count += 1
        total += size
        print(f'{size / GIB:6.2f} GiB  {path}')

    action = 'Removed' if args.apply else 'Eligible'
    print(f'{action}: {count} directories, {total / GIB:.2f} GiB')


if __name__ == '__main__':
    main()
