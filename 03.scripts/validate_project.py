#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# ============================================================================
# File     : validate_project.py
# Purpose  : Check a project against ProjectEngineer General MUST rules.
# Usage    : python3 validate_project.py <project_root> [--no-yaml] [--no-code-size] [--legacy-code]
# Outputs  : one line per check, summary, exit 1 on any FAIL.
# ============================================================================
"""Validate a project skeleton against ProjectEngineer General."""

import argparse
import ast
import os
import re
import sys
import tokenize

TOP_DIRS = ["00.topInfo", "01.src", "02.envs", "03.tools",
            "04.RAWDATA", "05.results", "99.temp"]
TOPINFO_DIRS = ["01.config", "02.activedoc", "99.history"]
SRC_DIRS = ["script", "logs", "envlists"]
STAGE_RE = re.compile(r"^\d{2}\.[a-z0-9_]+$")
CODE_EXTS = (".py", ".sh")
CODE_TARGET_LINES = 400
CODE_MAX_LINES = 800
FUNC_TARGET_LINES = 80
FUNC_MAX_LINES = 200
MAIN_MAX_LINES = 150

FIXED_DOCS = [
    "README.md",
    "00.topInfo/README.md",
    "00.topInfo/01.config/README.md",
    "00.topInfo/02.activedoc/README.md",
    "00.topInfo/02.activedoc/CURRENT.md",
    "00.topInfo/02.activedoc/PROGRESS.md",
    "00.topInfo/02.activedoc/DECISIONS.md",
    "01.src/README.md",
    "01.src/script/README.md",
    "01.src/script/AUDIT.md",
    "01.src/logs/README.md",
    "01.src/envlists/README.md",
    "02.envs/README.md",
    "03.tools/README.md",
    "04.RAWDATA/README.md",
    "04.RAWDATA/00.manifest/README.md",
    "05.results/README.md",
    "99.temp/README.md",
]

results = []  # (level, rule, message)


def add(level, rule, message):
    results.append((level, rule, message))


def exists(root, rel):
    return os.path.exists(os.path.join(root, rel))


def check_dirs(root):
    for name in TOP_DIRS:
        if os.path.isdir(os.path.join(root, name)):
            add("PASS", "G-LAY-01", "top-level dir exists: " + name)
        else:
            add("FAIL", "G-LAY-01", "missing top-level dir: " + name)
    for name in TOPINFO_DIRS:
        rel = os.path.join("00.topInfo", name)
        if os.path.isdir(os.path.join(root, rel)):
            add("PASS", "G-LAY-02", "00.topInfo subdir exists: " + name)
        else:
            add("FAIL", "G-LAY-02", "missing 00.topInfo subdir: " + name)
    for name in SRC_DIRS:
        rel = os.path.join("01.src", name)
        if os.path.isdir(os.path.join(root, rel)):
            add("PASS", "G-LAY-02", "01.src subdir exists: " + name)
        else:
            add("FAIL", "G-LAY-02", "missing 01.src subdir: " + name)
    for name in ("01.src/script/99.archive", "05.results/99.archive",
                 "00.topInfo/99.history"):
        if os.path.isdir(os.path.join(root, name)):
            add("PASS", "G-LAY-11", "archive dir exists: " + name)
        else:
            add("FAIL", "G-LAY-11", "missing archive dir: " + name)


def check_docs(root):
    for rel in FIXED_DOCS:
        path = os.path.join(root, rel)
        if not os.path.isfile(path):
            add("FAIL", "G-DOC-01", "missing doc: " + rel)
        elif os.path.getsize(path) < 50:
            add("FAIL", "G-DOC-01", "doc too small: " + rel)
        else:
            add("PASS", "G-DOC-01", "doc exists: " + rel)


def check_workflow(root):
    activedoc = os.path.join(root, "00.topInfo", "02.activedoc")
    current = os.path.join(activedoc, "CURRENT.md")
    if not os.path.isfile(current):
        return
    text = open(current, encoding="utf-8", errors="replace").read()
    matches = re.findall(r"`([^`]+_workflow_v\d+\.md)`", text)
    if not matches:
        add("FAIL", "G-DOC-03", "CURRENT.md does not name a workflow file")
        return
    target = matches[0]
    if os.path.isfile(os.path.join(activedoc, target)):
        add("PASS", "G-DOC-03", "CURRENT points to existing workflow: " + target)
    else:
        add("FAIL", "G-DOC-03", "CURRENT points to missing workflow: " + target)
    if re.match(r"^\d{4}-\d{2}-\d{2}_workflow_v\d+\.md$", target):
        add("PASS", "G-DOC-03", "workflow filename is dated: " + target)
    else:
        add("FAIL", "G-DOC-03", "workflow filename is not dated: " + target)


def check_stages(root):
    script = os.path.join(root, "01.src", "script")
    results_dir = os.path.join(root, "05.results")
    if not os.path.isdir(script):
        return
    if os.path.isdir(os.path.join(script, "00.lib")):
        add("FAIL", "G-LAY-05", "00.lib must be renamed to lib/")
    if os.path.isdir(os.path.join(script, "lib")):
        add("PASS", "G-LAY-05", "lib/ exists and is unnumbered")
    else:
        add("FAIL", "G-LAY-05", "missing lib/")
    if os.path.isfile(os.path.join(script, "lib", "run_wrapper.sh")):
        add("PASS", "G-RUN-13", "lib/run_wrapper.sh exists")
    else:
        add("WARN", "G-RUN-13",
            "missing lib/run_wrapper.sh; run six-piece records must be written by hand")

    if not os.path.isdir(os.path.join(script, "00.rawdata")):
        add("FAIL", "G-LAY-03", "missing 00.rawdata stage")
    else:
        add("PASS", "G-LAY-03", "00.rawdata stage exists")
        for name in ("README.md", "AUDIT.md"):
            rel = os.path.join("01.src", "script", "00.rawdata", name)
            if os.path.isfile(os.path.join(root, rel)):
                add("PASS", "G-DAT-02", "00.rawdata has " + name)
            else:
                add("FAIL", "G-DAT-02", "00.rawdata missing " + name)

    stages = []
    for name in sorted(os.listdir(script)):
        path = os.path.join(script, name)
        if not os.path.isdir(path):
            continue
        # 00.lib is a legacy library name; G-LAY-05 reports it separately.
        if name in ("lib", "00.lib", "99.archive"):
            continue
        if not STAGE_RE.match(name):
            add("FAIL", "G-LAY-07",
                "bad stage dir name: " + name +
                " (two digits only; insert a script like 02b.verb_noun.py inside an existing stage)")
            continue
        stages.append(name)

    if stages and stages[0] != "00.rawdata":
        add("FAIL", "G-LAY-04", "first stage must be 00.rawdata, got " + stages[0])
    elif stages:
        add("PASS", "G-LAY-04", "stage numbering starts at 00.rawdata")

    for name in stages:
        for doc in ("README.md", "AUDIT.md"):
            rel = os.path.join("01.src", "script", name, doc)
            if os.path.isfile(os.path.join(root, rel)):
                add("PASS", "G-DOC-08", "stage doc exists: " + name + "/" + doc)
            else:
                add("FAIL", "G-DOC-08", "stage doc missing: " + name + "/" + doc)
        if os.path.isdir(os.path.join(results_dir, name)):
            add("PASS", "G-LAY-06", "results mirror exists: " + name)
        else:
            add("FAIL", "G-LAY-06", "missing results mirror: " + name)


def check_config(root):
    cfg = os.path.join(root, "00.topInfo", "01.config")
    if not os.path.isdir(cfg):
        return
    paths = [n for n in os.listdir(cfg) if n.startswith("paths_") and n.endswith(".yaml")]
    if not paths:
        add("FAIL", "G-CFG-02", "no paths_<host>.yaml")
        return
    add("PASS", "G-CFG-02", "paths file(s): " + ", ".join(paths))
    if os.path.isfile(os.path.join(cfg, "pipeline.yaml")):
        add("PASS", "G-CFG-03", "pipeline.yaml exists")
    else:
        add("FAIL", "G-CFG-03", "missing pipeline.yaml")
    try:
        import yaml
    except ImportError:
        add("WARN", "G-CFG-02", "PyYAML not available; key check skipped")
        return
    for name in paths:
        data = yaml.safe_load(open(os.path.join(cfg, name), encoding="utf-8"))
        if not isinstance(data, dict):
            add("FAIL", "G-CFG-02", "paths file is not a mapping: " + name)
            continue
        needed = ["project", "execution", "dirs", "config",
                  "stages", "envs", "tools", "data"]
        missing = [key for key in needed if key not in data]
        if missing:
            add("FAIL", "G-CFG-02", name + " missing keys: " + ", ".join(missing))
        else:
            add("PASS", "G-CFG-02", name + " has required keys")


def check_hardcoded_paths(root):
    script = os.path.join(root, "01.src", "script")
    hits = []
    for base, _, files in os.walk(script):
        if "site-packages" in base:
            continue
        for name in files:
            if not name.endswith((".py", ".sh")):
                continue
            path = os.path.join(base, name)
            try:
                text = open(path, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if "/storage3/" in text or "/data/users/" in text:
                hits.append(os.path.relpath(path, root))
    if hits:
        add("FAIL", "G-CFG-04", "hardcoded storage paths: " + ", ".join(hits[:5]))
    else:
        add("PASS", "G-CFG-04", "no obvious hardcoded storage paths in scripts")


def count_lines(path):
    try:
        with open(path, "rb") as handle:
            return sum(1 for _ in handle)
    except OSError:
        return 0


def summarize_files(items, limit=5):
    shown = items[:limit]
    text = ", ".join("%s (%d lines)" % (rel, lines) for rel, lines in shown)
    if len(items) > limit:
        text += ", ... (%d more)" % (len(items) - limit)
    return text


def check_code_sizes(root):
    script = os.path.join(root, "01.src", "script")
    if not os.path.isdir(script):
        return
    oversized = []
    large = []
    for base, dirs, files in os.walk(script):
        dirs[:] = [d for d in dirs if d not in ("__pycache__", "99.archive")]
        for name in files:
            if not name.endswith(CODE_EXTS):
                continue
            path = os.path.join(base, name)
            lines = count_lines(path)
            rel = os.path.relpath(path, root)
            if lines > CODE_MAX_LINES:
                oversized.append((rel, lines))
            elif lines > CODE_TARGET_LINES:
                large.append((rel, lines))
    if oversized:
        add("FAIL", "G-COD-18",
            "source files exceed %d lines: %s" %
            (CODE_MAX_LINES, summarize_files(oversized)))
    else:
        add("PASS", "G-COD-18",
            "no source file exceeds %d lines" % CODE_MAX_LINES)
    if large:
        add("WARN", "G-COD-18",
            "source files exceed the %d-line target: %s" %
            (CODE_TARGET_LINES, summarize_files(large)))
    else:
        add("PASS", "G-COD-18",
            "no source file exceeds the %d-line target" % CODE_TARGET_LINES)


def iter_python_files(root):
    script = os.path.join(root, "01.src", "script")
    if not os.path.isdir(script):
        return
    for base, dirs, files in os.walk(script):
        dirs[:] = [d for d in dirs
                   if d not in ("__pycache__", "99.archive", "tests")]
        for name in sorted(files):
            if name.endswith(".py"):
                path = os.path.join(base, name)
                yield path, os.path.relpath(path, root)


def parse_python(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as handle:
            return ast.parse(handle.read(), filename=path)
    except (OSError, SyntaxError):
        return None


def summarize_locations(items, limit=5):
    shown = items[:limit]
    text = ", ".join("%s:%d" % (rel, line) for rel, line in shown)
    if len(items) > limit:
        text += ", ... (%d more)" % (len(items) - limit)
    return text


def summarize_named_functions(items, limit=5):
    shown = items[:limit]
    text = ", ".join("%s:%s (%d lines)" % (rel, name, lines)
                     for rel, name, lines in shown)
    if len(items) > limit:
        text += ", ... (%d more)" % (len(items) - limit)
    return text


def summarize_docstrings(items, limit=5):
    shown = items[:limit]
    text = ", ".join("%s:%s@%d" % (rel, name, line)
                     for rel, name, line in shown)
    if len(items) > limit:
        text += ", ... (%d more)" % (len(items) - limit)
    return text


def check_functions(root):
    oversized = []
    long_functions = []
    missing_docs = []
    for path, rel in iter_python_files(root):
        tree = parse_python(path)
        if tree is None:
            add("WARN", "G-COD-19", "cannot parse Python file: " + rel)
            continue
        for node in ast.walk(tree):
            if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                continue
            lines = (node.end_lineno or node.lineno) - node.lineno + 1
            top_level = node in tree.body
            is_main = top_level and node.name == "main"
            limit = MAIN_MAX_LINES if is_main else FUNC_MAX_LINES
            if lines > limit:
                oversized.append((rel, node.name, lines))
            elif lines > FUNC_TARGET_LINES:
                long_functions.append((rel, node.name, lines))
        for node in tree.body:
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if node.name.startswith("_"):
                    continue
                if not ast.get_docstring(node):
                    missing_docs.append((rel, node.name, node.lineno))
    if oversized:
        add("FAIL", "G-COD-19",
            "functions exceed their limit: " + summarize_named_functions(oversized))
    else:
        add("PASS", "G-COD-19", "no function exceeds its hard line limit")
    if long_functions:
        add("WARN", "G-COD-19",
            "functions exceed the %d-line target: %s" %
            (FUNC_TARGET_LINES, summarize_named_functions(long_functions)))
    else:
        add("PASS", "G-COD-19",
            "no function exceeds the %d-line target" % FUNC_TARGET_LINES)
    if missing_docs:
        add("WARN", "G-COD-21",
            "public functions/classes without docstrings: " +
            summarize_docstrings(missing_docs))
    else:
        add("PASS", "G-COD-21", "all public functions/classes have docstrings")


def check_asserts(root):
    hits = []
    for path, rel in iter_python_files(root):
        tree = parse_python(path)
        if tree is None:
            continue
        for node in ast.walk(tree):
            if isinstance(node, ast.Assert):
                hits.append((rel, node.lineno))
    if hits:
        add("FAIL", "G-COD-22",
            "bare assert in production code: " + summarize_locations(hits))
    else:
        add("PASS", "G-COD-22", "no bare assert in production code")


def semicolon_lines(path):
    hits = []
    try:
        with open(path, "rb") as handle:
            for token in tokenize.tokenize(handle.readline):
                if token.type == tokenize.OP and token.string == ";":
                    hits.append(token.start[0])
    except (OSError, tokenize.TokenError, IndentationError):
        pass
    return hits


def check_formatting(root):
    semicolons = []
    zero_blank = []
    self_source = []
    patterns = (
        "count_lines(__file__)",
        "open(__file__",
        "Path(__file__).read_text",
        "Path(__file__).read_bytes",
    )
    for path, rel in iter_python_files(root):
        for line_no in semicolon_lines(path):
            semicolons.append((rel, line_no))
        try:
            with open(path, encoding="utf-8", errors="replace") as handle:
                text = handle.read()
        except OSError:
            continue
        lines = text.splitlines()
        if len(lines) > 50 and all(line.strip() for line in lines):
            zero_blank.append((rel, len(lines)))
        for line_no, line in enumerate(lines, 1):
            if any(pattern in line for pattern in patterns):
                self_source.append((rel, line_no))
    if semicolons:
        add("WARN", "G-COD-20",
            "semicolon-joined statements/imports: " + summarize_locations(semicolons))
    else:
        add("PASS", "G-COD-20", "no semicolon-joined statements/imports")
    if zero_blank:
        add("WARN", "G-COD-20",
            "files with no blank lines: " +
            ", ".join("%s (%d lines)" % item for item in zero_blank[:5]))
    else:
        add("PASS", "G-COD-20", "no zero-blank-line source files")
    if self_source:
        add("FAIL", "G-COD-20",
            "production code reads its own source: " +
            summarize_locations(self_source))
    else:
        add("PASS", "G-COD-20", "no self-referential source checks")


def check_generated_docs(root):
    hits = []
    for path, rel in iter_python_files(root):
        try:
            with open(path, encoding="utf-8", errors="replace") as handle:
                for line_no, line in enumerate(handle, 1):
                    if ".replace(" in line and any(
                            word in line for word in ("README", "MANIFEST", "manifest")):
                        hits.append((rel, line_no))
        except OSError:
            continue
    if hits:
        add("WARN", "G-DOC-15",
            "possible exact-string patch of generated docs: " +
            summarize_locations(hits))
    else:
        add("PASS", "G-DOC-15", "no obvious exact-string patch of generated docs")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project_root")
    parser.add_argument("--no-yaml", action="store_true")
    parser.add_argument("--no-code-size", action="store_true")
    parser.add_argument("--legacy-code", action="store_true")
    args = parser.parse_args()
    root = os.path.abspath(args.project_root)
    if not os.path.isdir(root):
        print("ERROR: not a directory: " + root)
        return 2

    check_dirs(root)
    check_docs(root)
    check_workflow(root)
    check_stages(root)
    if not args.no_yaml:
        check_config(root)
    check_hardcoded_paths(root)
    if args.legacy_code:
        add("WARN", "G-COD-18..22",
            "code-quality checks skipped by --legacy-code; not valid for acceptance")
    else:
        if not args.no_code_size:
            check_code_sizes(root)
        check_functions(root)
        check_asserts(root)
        check_formatting(root)
        check_generated_docs(root)

    fails = [item for item in results if item[0] == "FAIL"]
    warns = [item for item in results if item[0] == "WARN"]
    passes = [item for item in results if item[0] == "PASS"]

    for level, rule, message in results:
        print("[%s] %-10s %s" % (level, rule, message))
    print()
    print("Summary: %d passed, %d failed, %d warnings" %
          (len(passes), len(fails), len(warns)))
    if fails:
        print("Result: FAIL")
        return 1
    print("Result: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
