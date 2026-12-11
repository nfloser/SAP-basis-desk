"""Check static project dependencies, install order and demo isolation.

This is intentionally not an ABAP semantic checker or security certification.
"""
import json
import re
from pathlib import Path
from export_portable import strip_tree, PORTABLE_INTERFACES

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
SUBMIT_REF = re.compile(r"\bSUBMIT\s+(zbd_\w+)\b", re.I)
REF = re.compile(r"\b(?:zcl_bd_|zif_bd_)\w+\b", re.I)


def references(source):
    # Ignore comment-only lines; retain template expressions and ordinary code.
    code = "\n".join(line for line in source.splitlines()
                     if not line.lstrip().startswith(("*", '"')))
    return {match.lower() for match in REF.findall(code) + SUBMIT_REF.findall(code)}


def verify_order(graph, order):
    if len(order) != len(set(order)) or set(order) != set(graph):
        raise ValueError("Install order must list every object exactly once")
    positions = {name: index for index, name in enumerate(order)}
    for name, dependencies in graph.items():
        for dep in dependencies:
            if dep not in graph:
                raise ValueError(f"{name}: unknown project dependency {dep}")
            if positions[dep] >= positions[name]:
                raise ValueError(f"{name}: dependency {dep} must precede it")


def verify_portable(sources, optional):
    for name, source in sources.items():
        if name in optional:
            continue
        leaked = references(source) & optional
        if leaked:
            raise ValueError(f"{name}: optional dependency in portable code: {sorted(leaked)}")


def verify_demo_source(name, source):
    code = "\n".join(line.split('"', 1)[0] for line in source.splitlines()
                     if not line.lstrip().startswith("*"))
    if re.search(r"^\s*(SELECT\s+|EXEC\s+SQL\b|OPEN\s+CURSOR\b|"
                 r"COMMIT\s+WORK\b|ROLLBACK\s+WORK\b)", code, re.I | re.M):
        raise ValueError(f"{name}: unexpected database statement in synthetic demo")
    for match in re.finditer(r"\bCALL\s+FUNCTION\s+([^\s.]+)", code, re.I):
        if match.group(1).upper() != "'POPUP_GET_VALUES'":
            raise ValueError(f"{name}: unexpected function module in synthetic demo")
    if re.search(r"\bDESTINATION\b", code, re.I):
        raise ValueError(f"{name}: unexpected RFC destination in synthetic demo")


def main():
    modules = json.loads((ROOT / "tools/modules.json").read_text(encoding="utf-8"))
    optional = {m["global"] for m in modules if m["optional"]}
    optional.add("zbd_local_check")
    sources = {}
    for pattern in ("*.clas.abap", "*.intf.abap", "*.prog.abap"):
        for path in SRC.glob(pattern):
            sources[path.name.split(".")[0]] = path.read_text(encoding="utf-8")
    optional.update(name for name in sources if name.startswith('zif_bd_')
                    and name not in PORTABLE_INTERFACES)
    graph = {name: references(source) - {name} for name, source in sources.items()}
    install = (ROOT / "docs/install-order.md").read_text(encoding="utf-8")
    order = [name.lower() for name in re.findall(r"^\d+\. `(\w+)`", install, re.M)]
    verify_order(graph, order)
    portable = dict(sources)
    portable["zbd_explorer"] = strip_tree(sources["zbd_explorer"])
    for path in SRC.glob("*.clas.testclasses.abap"):
        name = path.name.split(".")[0]
        if name not in optional:
            portable[name + ".tests"] = path.read_text(encoding="utf-8")
    verify_portable(portable, optional)
    # The unconnected remote port/router must never be reached by the default UI.
    remote = {"zif_bd_remote_transport", "zcl_bd_remote_router"}
    review = {"zif_bd_review_gateway", "zcl_bd_review_transition", "zcl_bd_execution_cursor"}
    for name, source in sources.items():
        if name not in review and references(source) & review:
            raise ValueError(f"{name}: unconnected review boundary wired into demo")
        if name not in remote and references(source) & remote:
            raise ValueError(f"{name}: remote boundary wired into synthetic application")
        # Native candidates are isolated by check_modules.py.
        if name not in {"zcl_bd_local_role_reader", "zcl_bd_local_member_reader",
                        "zcl_bd_local_assign_reader"}:
            verify_demo_source(name, source)
    test_pattern = re.compile(r"\bMETHODS\s+\w+\s+FOR\s+TESTING\b", re.I)
    tests = sum(len(test_pattern.findall(p.read_text(encoding="utf-8")))
                for p in SRC.glob("*.clas.testclasses.abap"))
    portable_tests = len(test_pattern.findall(
        (ROOT / "portable/zbd_explorer.prog.abap").read_text(encoding="utf-8")))
    print(f"Verified {len(order)} objects in dependency order; "
          f"{tests} ABAP Unit declarations, {portable_tests} portable. "
          "ABAP Unit was not executed.")


if __name__ == "__main__":
    main()
