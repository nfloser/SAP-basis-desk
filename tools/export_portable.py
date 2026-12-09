"""Export the copy/paste-first SALV report without optional GUI tree classes."""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "src/zbd_explorer.prog.abap"
TARGET = ROOT / "portable/zbd_explorer.prog.abap"
BEGIN = "* BEGIN OPTIONAL TREE"
END = "* END OPTIONAL TREE"


def strip_tree(source: str) -> str:
    lines = []
    skipping = False
    regions = 0
    for line in source.splitlines(keepends=True):
        marker = line.rstrip("\r\n")
        if marker == BEGIN:
            if skipping:
                raise ValueError("Nested optional tree region")
            skipping = True
            regions += 1
        elif marker == END:
            if not skipping:
                raise ValueError("Unmatched optional tree end")
            skipping = False
        elif not skipping:
            lines.append(line)
    if skipping or regions != 4:
        raise ValueError("Expected four complete optional tree regions")
    result = "".join(lines)
    forbidden = ("lcl_explorer", "lcl_landscape", "p_tree", "cl_gui_")
    if any(token in result.lower() for token in forbidden):
        raise ValueError("Unexpected GUI tree reference in portable source")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    expected = strip_tree(SOURCE.read_text(encoding="utf-8"))
    if args.check:
        if not TARGET.exists() or TARGET.read_text(encoding="utf-8") != expected:
            raise SystemExit("Portable report is stale. Run tools/export_portable.py.")
        print("Portable report matches canonical source.")
    else:
        TARGET.parent.mkdir(parents=True, exist_ok=True)
        TARGET.write_text(expected, encoding="utf-8")


if __name__ == "__main__":
    main()
