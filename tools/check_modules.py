"""Check repository object metadata, module manifest and test placement."""
import json
import re
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"


def main():
    modules = json.loads((ROOT / "tools/modules.json").read_text(encoding="utf-8"))
    expected_classes = {m["global"] for m in modules}
    actual_classes = {p.name.removesuffix(".clas.abap") for p in SRC.glob("*.clas.abap")}
    assert len(modules) == len(expected_classes), "Duplicate manifest entry"
    assert actual_classes == expected_classes, "Manifest/class mismatch"
    expected_tests = {m["global"] for m in modules if m["tests"]}
    actual_tests = {p.name.removesuffix(".clas.testclasses.abap")
                    for p in SRC.glob("*.clas.testclasses.abap")}
    assert actual_tests == expected_tests, "Manifest/test mismatch"
    for m in modules:
        name = m["global"]
        source = (SRC / (name + ".clas.abap")).read_text(encoding="utf-8")
        assert source.startswith("CLASS " + name + " DEFINITION PUBLIC FINAL CREATE PUBLIC.")
        xml = ET.parse(SRC / (name + ".clas.xml"))
        assert xml.findtext(".//VSEOCLASS/CLSNAME") == name.upper()
        assert (xml.findtext(".//VSEOCLASS/WITH_UNIT_TESTS") == "X") == m["tests"]
        assert not re.search(r"^CLASS lcl_", source, re.M), "Local domain class in global source"
    interfaces = {"zif_bd_types", "zif_bd_inventory", "zif_bd_role_reader"}
    assert {p.name.removesuffix(".intf.abap") for p in SRC.glob("*.intf.abap")} == interfaces
    for name in sorted(interfaces):
        assert (SRC / (name + ".intf.abap")).exists()
        xml = ET.parse(SRC / (name + ".intf.xml"))
        assert xml.findtext(".//VSEOINTERF/CLSNAME") == name.upper()
    report = (SRC / "zbd_explorer.prog.abap").read_text(encoding="utf-8")
    assert not re.search(r"^(CLASS|INTERFACE) ", report, re.M), "Domain definitions in report"
    # Keep the real SAP reader isolated from the default demo dependency graph.
    live_classes = {"zcl_bd_local_role_reader", "zcl_bd_local_role_policy"}
    assert live_classes <= {m["global"] for m in modules if m["optional"]}
    live_reference = re.compile(r"\b(?:zcl_bd_local_role_reader|zcl_bd_local_role_policy)\b", re.I)
    for path in SRC.glob("*.abap"):
        if path.name.startswith(tuple(name + "." for name in live_classes)):
            continue
        assert not live_reference.search(path.read_text(encoding="utf-8")), (
            f"Unexpected live-reader dependency in {path.name}"
        )
    portable = (ROOT / "portable/zbd_explorer.prog.abap").read_text(encoding="utf-8")
    assert not re.search(r"\b(?:lcl_local_role_reader|lcl_local_role_policy|VIEW_AUTHORITY_CHECK)\b",
                         portable, re.I), "Live read leaked into portable demo"

    # Structural regression guard only; this does not prove SAP authorization semantics.
    live = (SRC / "zcl_bd_local_role_reader.clas.abap").read_text(encoding="utf-8")
    live_code = "\n".join(line.split('"', 1)[0] for line in live.splitlines()).upper()
    assert not re.search(r"\b(CLIENT SPECIFIED|USING CLIENT|DESTINATION|INSERT|UPDATE|MODIFY|DELETE|COMMIT WORK)\b",
                         live_code), "Unexpected cross-client, remote or write operation"
    ordered = ["=>CHECK_SCOPE(", "AUTHORITY-CHECK OBJECT 'S_USER_AGR'",
               "CHECK_TABLE( 'AGR_DEFINE' )", "CHECK_TABLE( 'AGR_FLAGS' )", "SELECT D~AGR_NAME"]
    positions = [live_code.index(token) for token in ordered]
    assert positions == sorted(positions) and len(set(positions)) == len(positions)
    for file in [ROOT / ".abapgit.xml", *SRC.glob("*.xml")]:
        ET.parse(file)
    print(f"Validated {len(modules)} global classes, {len(interfaces)} interfaces and {len(actual_tests)} test includes.")


if __name__ == "__main__":
    main()
