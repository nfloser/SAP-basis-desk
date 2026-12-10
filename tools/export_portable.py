"""Generate the optional standalone demo from canonical global ABAP objects."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
TARGET = ROOT / "portable/zbd_explorer.prog.abap"
BEGIN = "* BEGIN OPTIONAL TREE"
END = "* END OPTIONAL TREE"
PORTABLE_INTERFACES = ("zif_bd_types", "zif_bd_inventory", "zif_bd_role_reader")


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
        raise ValueError("Expected four modular report regions")
    return "".join(lines)


def render() -> str:
    modules = json.loads((ROOT / "tools/modules.json").read_text(encoding="utf-8"))
    names = {m["global"]: m["local"] for m in modules}
    names["zif_bd_inventory"] = "lif_inventory"
    names["zif_bd_role_reader"] = "lif_role_reader"
    pattern = re.compile(r"\b(" + "|".join(names) + r")\b")

    def read(name):
        return (SRC / name).read_text(encoding="utf-8")

    def localize(source):
        source = pattern.sub(lambda m: names[m.group(0)], source.replace("zif_bd_types=>", ""))
        source = re.sub(r"^CLASS (lcl_\w+) DEFINITION PUBLIC FINAL CREATE PUBLIC\.",
                        r"CLASS \1 DEFINITION FINAL.", source, flags=re.M)
        return re.sub(r"^INTERFACE (lif_\w+) PUBLIC\.", r"INTERFACE \1.", source, flags=re.M)

    types = read("zif_bd_types.intf.abap").splitlines()
    if types[0] != "INTERFACE zif_bd_types PUBLIC." or types[-1] != "ENDINTERFACE.":
        raise ValueError("Unexpected shared type interface shape")
    shared = "\n".join(line[2:] if line.startswith("  ") else line for line in types[1:-1])
    included = [m for m in modules if not m["optional"]]
    report = read("zbd_explorer.prog.abap")
    if not report.startswith("REPORT zbd_explorer.\n\n"):
        raise ValueError("Unexpected report header")
    parts = ["REPORT zbd_explorer.\n", shared]
    parts += [localize(read(name + ".intf.abap")) for name in PORTABLE_INTERFACES[1:]]
    parts += [localize(read(m["global"] + ".clas.abap")) for m in included]
    parts += [localize(read(m["global"] + ".clas.testclasses.abap")) for m in included if m["tests"]]
    parts += [strip_tree(localize(report.split("\n\n", 1)[1]))]
    result = "\n\n".join(p.rstrip() for p in parts) + "\n"
    if re.search(r"\b(?:zcl_bd_|zif_bd_|p_tree|lcl_explorer|lcl_landscape|cl_gui_)", result, re.I):
        raise ValueError("Unexpected global or tree dependency in portable report")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    expected = render()
    if args.check:
        if not TARGET.exists() or TARGET.read_text(encoding="utf-8") != expected:
            raise SystemExit("Portable report is stale. Run tools/export_portable.py.")
        print("Portable report matches canonical modules.")
    else:
        TARGET.parent.mkdir(parents=True, exist_ok=True)
        TARGET.write_text(expected, encoding="utf-8")


if __name__ == "__main__":
    main()
