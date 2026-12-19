"""WCAG contrast check for the final B5 palette.

Reads the Dart color tokens (single source of truth) and prints a table.
Minimums: 4.5:1 for body/small text, 3:1 for large text and icons.
Run: python docs/restyle_previews/contrast_check.py
"""
import re
import sys


def load_colors(mode):
    src = open("lib/core/theme/app_colors.dart", encoding="utf-8").read()
    m = re.search(r"static const AppColors " + mode + r"\s*=\s*AppColors\((.*?)\);",
                  src, re.S)
    return dict(re.findall(r"(\w+):\s*Color\(0xFF([0-9A-Fa-f]{6})\)", m.group(1)))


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
    ("tertiary/background", "textTertiary", "background", 4.5),
    ("text/surface", "textPrimary", "surface", 4.5),
    ("secondary/surface", "textSecondary", "surface", 4.5),
    ("tertiary/surface", "textTertiary", "surface", 4.5),
    ("tertiary/surfaceAlt", "textTertiary", "surfaceAlt", 4.5),
    ("onPrimary/primary", "onPrimary", "primary", 4.5),
    ("hover button", "onPrimary", "primaryHover", 4.5),
    ("chip text/chip bg", "primary", "primaryContainer", 4.5),
    ("error/surface", "error", "surface", 4.5),
]

TYPES = ["Website", "Social", "Video", "Image", "Article", "Note", "Custom"]


def check(mode, colors):
    rows, fails = [], []
    label_mode = mode
    for label, fg, bg, need in PAIRS:
        r = ratio(colors[fg], colors[bg])
        ok = r >= need
        rows.append((label, "#" + colors[fg], "#" + colors[bg], r, need, ok))
        if not ok:
            fails.append(f"{label_mode}: {label} {r:.2f} < {need}")
    for t in TYPES:
        bg, fg = f"type{t}Bg", f"type{t}Fg"
        r = ratio(colors[fg], colors[bg])
        ok = r >= 4.5
        rows.append((f"badge {t}", "#" + colors[fg], "#" + colors[bg], r, 4.5, ok))
        if not ok:
            fails.append(f"{label_mode}: badge {t} {r:.2f} < 4.5")
    # Component-specific pairs named in the B5 brief.
    extra = [
        ("Go Pro chip (normal)", "primary", "primaryContainer", 4.5),
        ("Go Pro chip (S09 soft)", "primary", "surfaceAlt", 4.5),
        ("POPULAR pill", "onPrimary", "primary", 4.5),
        ("Nav indicator icon", "primary", "primaryContainer", 3.0),
        ("Nav selected label", "primary", "surface", 4.5),
        ("Tooltip", "background", "textPrimary", 4.5),
    ]
    for label, fg, bg, need in extra:
        r = ratio(colors[fg], colors[bg])
        ok = r >= need
        rows.append((label, "#" + colors[fg], "#" + colors[bg], r, need, ok))
        if not ok:
            fails.append(f"{label_mode}: {label} {r:.2f} < {need}")
    return rows, fails


def main():
    all_fails = []
    for mode in ("light", "dark"):
        colors = load_colors(mode)
        rows, fails = check(mode, colors)
        all_fails += fails
        print(f"\n=== Final palette / {mode} ===")
        print(f"{'pair':25} {'fg':8} {'bg':8} {'ratio':>6} {'min':>4}  ok")
        for r_name, fg, bg, r, need, ok in rows:
            print(f"{r_name:25} {fg}  {bg}  {r:6.2f} {need:4.1f}  "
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
