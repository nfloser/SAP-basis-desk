"""Copy canonical GUI-independent objects to an isolated transpiler workspace."""
import argparse
import json
import re
import shutil
from pathlib import Path
from check_dependencies import references

ROOT = Path(__file__).resolve().parents[1]
# This is an explicit platform exclusion, not a failing-test skip.
# Every remaining class has a native ABAP Unit include and is copied unchanged.
NATIVE_ONLY = {
    "zcl_bd_gui_explorer", "zcl_bd_gui_basket",
    "zcl_bd_gui_drag", "zcl_bd_drag_payload", "zcl_bd_alv",
    "zcl_bd_ui_inventory", "zcl_bd_ui_migration", "zcl_bd_ui_transport",
    "zcl_bd_local_role_reader", "zcl_bd_local_member_reader", "zcl_bd_local_assign_reader",
}
TEST = re.compile(r"\bMETHODS\s+(\w+)\s+FOR\s+TESTING\b", re.I)


def prepare(destination):
    destination = destination.resolve()
    if destination.exists():
        raise ValueError("Off-stack workspace must not exist yet")
    source = destination / "src"
    source.mkdir(parents=True)
    modules = json.loads((ROOT / "tools/modules.json").read_text())
    known = {m["global"] for m in modules}
    if not NATIVE_ONLY <= known:
        raise ValueError("Update explicit native-only list")
    selected = known - NATIVE_ONLY
    paths = list((ROOT / "src").glob("*.intf.*"))
    interfaces = {p.name.split(".")[0] for p in paths}
    for module in modules:
        name = module["global"]
        if name in selected:
            if not module["tests"]:
                raise ValueError(f"{name}: add unit tests or document exclusion")
            paths.extend((ROOT / "src").glob(name + ".clas.*"))
    expected = []
    for path in sorted(paths):
        if path.suffix == ".abap":
            content = path.read_text(encoding="utf-8")
            foreign = references(content) - selected - interfaces
            if foreign:
                raise ValueError(f"{path.name}: off-stack dependency {sorted(foreign)}")
            if path.name.endswith(".testclasses.abap"):
                expected.extend([path.name.split(".")[0].upper(), method.lower()]
                                for method in TEST.findall(content))
        shutil.copyfile(path, source / path.name)
    if not expected or len(expected) != len({tuple(x) for x in expected}):
        raise ValueError("No tests or ambiguous method identities")
    shutil.copyfile(ROOT / "tools/offstack-transpile.json", destination / "abap_transpile.json")
    (destination / "expected-tests.json").write_text(json.dumps(expected, indent=2))
    print(f"Prepared {len(selected)} classes, {len(expected)} existing test methods; "
          "native SAP GUI/report objects are excluded.")


def verify_log(destination):
    expected = json.loads((destination / "expected-tests.json").read_text())
    output = (destination / "unit.log").read_text(encoding="utf-8")
    ran = re.findall(r"^([A-Z0-9_]+): running \w+->(\w+)\s*$", output, re.M | re.I)
    actual = [[obj.upper(), method.lower()] for obj, method in ran]
    if sorted(actual) != sorted(expected):
        raise ValueError(f"Runner did not execute all expected tests: "
                         f"expected {len(expected)}, saw {len(actual)}")
    print(f"All {len(actual)} expected off-stack test methods were executed.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--verify-log", action="store_true")
    args = parser.parse_args()
    if args.verify_log:
        verify_log(args.destination)
    else:
        prepare(args.destination)
