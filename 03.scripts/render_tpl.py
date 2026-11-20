#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# ============================================================================
# File     : render_tpl.py
# Purpose  : Replace {{KEY}} placeholders in one file, or across a tree.
# Inputs   : src dest [--map FILE] [KEY=VALUE ...]   (single-file mode)
#            --tree ROOT --map FILE                  (tree mode)
#            --check ROOT                            (report leftovers only)
# Outputs  : rendered files; exit 0 ok, 2 usage, 3 unresolved placeholders.
# Host     : any (plain Python 3, no third-party packages)
# Notes    : Values come from --map first, then KEY=VALUE overrides.
#            Unknown placeholders are never silently dropped: they fail.
# ============================================================================
"""Render ProjectEngineer {{...}} templates. Single source, explicit failures."""

import os
import re
import sys

PLACEHOLDER = re.compile(r"\{\{([A-Z0-9_]+)\}\}")


def die(msg, code=2):
    sys.stderr.write("ERROR: %s\n" % msg)
    sys.exit(code)


def read_map(path):
    mapping = {}
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            key, sep, value = line.partition("=")
            if not sep:
                die("bad map line (need KEY=VALUE): %s" % line)
            mapping[key.strip()] = value
    return mapping


def apply_overrides(mapping, pairs):
    for pair in pairs:
        key, sep, value = pair.partition("=")
        if not sep:
            die("bad override (need KEY=VALUE): %s" % pair)
        mapping[key] = value
    return mapping


def render_text(text, mapping):
    missing = []

    def substitute(match):
        key = match.group(1)
        if key in mapping:
            return mapping[key]
        missing.append(key)
        return match.group(0)

    return PLACEHOLDER.sub(substitute, text), sorted(set(missing))


def write_file(path, text):
    parent = os.path.dirname(path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(text)


def render_single(src, dest, mapping):
    try:
        with open(src, encoding="utf-8") as handle:
            text = handle.read()
    except OSError as exc:
        die("cannot read %s: %s" % (src, exc))
    out, missing = render_text(text, mapping)
    if missing:
        die("unresolved placeholders in %s: %s" % (src, ", ".join(missing)), 3)
    write_file(dest, out)
    return 0


def scan_tree(root):
    hits = []
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in (".git", "__pycache__")]
        for name in sorted(files):
            if not name.endswith((".md", ".yaml", ".yml", ".py", ".sh", ".txt")):
                continue
            path = os.path.join(base, name)
            try:
                with open(path, encoding="utf-8") as handle:
                    text = handle.read()
            except (OSError, UnicodeDecodeError):
                continue
            _, missing = render_text(text, {})
            if missing:
                hits.append((os.path.relpath(path, root), missing))
    return hits


def render_tree(root, mapping):
    changed = 0
    problems = []
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in (".git", "__pycache__")]
        for name in sorted(files):
            if not name.endswith((".md", ".yaml", ".yml", ".py", ".sh", ".txt")):
                continue
            path = os.path.join(base, name)
            try:
                with open(path, encoding="utf-8") as handle:
                    text = handle.read()
            except (OSError, UnicodeDecodeError):
                continue
            if "{{" not in text:
                continue
            out, missing = render_text(text, mapping)
            if missing:
                problems.append((os.path.relpath(path, root), missing))
                continue
            write_file(path, out)
            changed += 1
    if problems:
        for rel, missing in problems:
            sys.stderr.write("ERROR: unresolved in %s: %s\n" % (rel, ", ".join(missing)))
        sys.exit(3)
    return changed


def parse_args(argv):
    tree = None
    check = None
    map_file = None
    positional = []
    pairs = []
    i = 0
    while i < len(argv):
        arg = argv[i]
        if arg == "--tree":
            i += 1
            tree = argv[i] if i < len(argv) else die("--tree needs a directory")
        elif arg == "--check":
            i += 1
            check = argv[i] if i < len(argv) else die("--check needs a directory")
        elif arg == "--map":
            i += 1
            map_file = argv[i] if i < len(argv) else die("--map needs a file")
        elif "=" in arg and "/" not in arg.split("=", 1)[0]:
            pairs.append(arg)
        else:
            positional.append(arg)
        i += 1
    return tree, check, map_file, positional, pairs


def main(argv):
    tree, check, map_file, positional, pairs = parse_args(argv)
    mapping = read_map(map_file) if map_file else {}
    apply_overrides(mapping, pairs)

    if check:
        hits = scan_tree(check)
        for rel, missing in hits:
            print("%s: %s" % (rel, ", ".join(missing)))
        if hits:
            return 3
        print("no unresolved placeholders under %s" % check)
        return 0

    if tree:
        if not map_file:
            die("--tree requires --map")
        changed = render_tree(tree, mapping)
        print("rendered %d file(s) under %s" % (changed, tree))
        return 0

    if len(positional) != 2:
        die("usage: render_tpl.py <src> <dest> [--map FILE] [KEY=VALUE ...]")
    return render_single(positional[0], positional[1], mapping)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
