#!/usr/bin/env python3
"""打包干净的分发快照 ios-game-advisor.skill（仅含 SKILL.md、references/、scripts/）。"""

import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT.parent / "ios-game-advisor.skill"
SKILL_NAME = "ios-game-advisor"
INCLUDE_DIRS = ["references", "scripts"]


def collect():
    files = [ROOT / "SKILL.md"]
    for d in INCLUDE_DIRS:
        files.extend(sorted((ROOT / d).rglob("*")))
    return [f for f in files if f.is_file()
            and "__pycache__" not in f.parts
            and f.name != ".DS_Store"]


def validate():
    text = (ROOT / "SKILL.md").read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        sys.exit("错误：SKILL.md 缺少 YAML frontmatter")
    end = text.find("\n---\n", 4)
    if end == -1:
        sys.exit("错误：SKILL.md frontmatter 未闭合")
    fm = text[4:end]
    for key in ("name:", "description:"):
        if key not in fm:
            sys.exit(f"错误：frontmatter 缺少 {key}")


def main():
    validate()
    files = collect()
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in files:
            zf.write(f, f"{SKILL_NAME}/{f.relative_to(ROOT)}")
    print(f"已打包 {len(files)} 个文件 -> {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
