"""WCAG contrast check for the current palette and the three B4 candidates.

Reads the Dart palette sources (single source of truth) and prints a table.
Minimums: 4.5:1 for body/small text, 3:1 for large text and icons.
Run: python docs/restyle_previews/contrast_check.py
"""
import re
import sys


def load_colors(path, block_name):
    src = open(path, encoding="utf-8").read()
    m = re.search(block_name + r"\s*=.*?\((.*?)\);", src, re.S)
    body = m.group(1)
    return dict(re.findall(r"(\w+):\s*Color\(0xFF([0-9A-Fa-f]{6})\)", body))


def load_candidate(path, mode):
    return load_colors(path, r"static final AppColors " + mode)


def load_current(mode):
    return load_colors("lib/core/theme/app_colors.dart",
                       "static const AppColors " + mode)


def lum(hexcolor):
    r, g, b = (int(hexcolor[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    def lin(c):
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def ratio(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


PAIRS = [
    ("text/background", "textPrimary", "background", 4.5),
    ("secondary/background", "textSecondary", "background", 4.5),
    ("text/surface", "textPrimary", "surface", 4.5),
    ("secondary/surface", "textSecondary", "surface", 4.5),
    ("onPrimary/primary", "onPrimary", "primary", 4.5),
    ("chip text/chip bg", "primary", "primaryContainer", 4.5),
]

TYPES = ["Website", "Social", "Video", "Image", "Article", "Note", "Custom"]


def check(name, colors):
    rows, fails = [], []
    for label, fg, bg, need in PAIRS:
        r = ratio(colors[fg], colors[bg])
        ok = r >= need
        rows.append((label, colors[fg], colors[bg], r, need, ok))
        if not ok:
            fails.append(f"{name}: {label} {r:.2f} < {need}")
    for t in TYPES:
        bg, fg = f"type{t}Bg", f"type{t}Fg"
        r = ratio(colors[fg], colors[bg])
        ok = r >= 4.5
        rows.append((f"badge {t}", colors[fg], colors[bg], r, 4.5, ok))
        if not ok:
            fails.append(f"{name}: badge {t} {r:.2f} < 4.5")
    return rows, fails


def main():
    sources = [("Current", None)]
    for key, label in (("a", "Candidate A"), ("b", "Candidate B"),
                       ("c", "Candidate C")):
        sources.append((label, f"lib/core/theme/palettes/candidate_{key}_colors.dart"))
    all_fails = []
    for label, path in sources:
        for mode in ("light", "dark"):
            colors = (load_current(mode) if path is None
                      else load_candidate(path, mode))
            rows, fails = check(f"{label} {mode}", colors)
            all_fails += fails
            print(f"\n=== {label} / {mode} ===")
            print(f"{'pair':22} {'fg':8} {'bg':8} {'ratio':>6} {'min':>4}  ok")
            for r_name, fg, bg, r, need, ok in rows:
                print(f"{r_name:22} #{fg}  #{bg}  {r:6.2f} {need:4.1f}  "
                      f"{'PASS' if ok else 'FAIL'}")
    print()
    if all_fails:
        print("FAILURES:")
        for f in all_fails:
            print(" -", f)
        sys.exit(1)
    print("ALL CONTRAST CHECKS PASS")


if __name__ == "__main__":
    main()
