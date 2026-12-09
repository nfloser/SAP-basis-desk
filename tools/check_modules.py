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
    interfaces = {"zif_bd_types", "zif_bd_inventory", "zif_bd_role_reader", "zif_bd_remote_transport", "zif_bd_review_gateway"}
    assert {p.name.removesuffix(".intf.abap") for p in SRC.glob("*.intf.abap")} == interfaces
    for name in sorted(interfaces):
        assert (SRC / (name + ".intf.abap")).exists()
        xml = ET.parse(SRC / (name + ".intf.xml"))
        assert xml.findtext(".//VSEOINTERF/CLSNAME") == name.upper()
    report = (SRC / "zbd_explorer.prog.abap").read_text(encoding="utf-8")
    assert not re.search(r"^(CLASS|INTERFACE) ", report, re.M), "Domain definitions in report"
    for file in [ROOT / ".abapgit.xml", *SRC.glob("*.xml")]:
        ET.parse(file)
    print(f"Validated {len(modules)} global classes, {len(interfaces)} interfaces and {len(actual_tests)} test includes.")


if __name__ == "__main__":
    main()
