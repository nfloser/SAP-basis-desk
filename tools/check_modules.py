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
    interfaces = {"zif_bd_types", "zif_bd_inventory", "zif_bd_role_reader", "zif_bd_membership_reader", "zif_bd_assignment_reader", "zif_bd_remote_transport", "zif_bd_review_gateway"}
    assert {p.name.removesuffix(".intf.abap") for p in SRC.glob("*.intf.abap")} == interfaces
    for name in sorted(interfaces):
        assert (SRC / (name + ".intf.abap")).exists()
        xml = ET.parse(SRC / (name + ".intf.xml"))
        assert xml.findtext(".//VSEOINTERF/CLSNAME") == name.upper()
    report = (SRC / "zbd_explorer.prog.abap").read_text(encoding="utf-8")
    assert not re.search(r"^(CLASS|INTERFACE) ", report, re.M), "Domain definitions in report"
    # Keep the real SAP reader isolated from the default demo dependency graph.
    live_classes = {"zcl_bd_local_role_reader", "zcl_bd_local_role_policy",
                    "zcl_bd_local_member_reader", "zcl_bd_local_member_policy",
                    "zcl_bd_local_assign_reader", "zcl_bd_local_assign_policy"}
    assert live_classes <= {m["global"] for m in modules if m["optional"]}
    live_reference = re.compile(r"\b(?:" + "|".join(sorted(live_classes)) + r"|zif_bd_membership_reader|zif_bd_assignment_reader)\b", re.I)
    sandbox_report = SRC / "zbd_local_check.prog.abap"
    assert sandbox_report.is_file(), "Missing local sandbox report"
    for path in SRC.glob("*.abap"):
        if path == sandbox_report:
            continue
        if path.name.startswith(tuple(name + "." for name in live_classes | {"zif_bd_membership_reader", "zif_bd_assignment_reader"})):
            continue
        assert not live_reference.search(path.read_text(encoding="utf-8")), (
            f"Unexpected live-reader dependency in {path.name}"
        )
    portable = (ROOT / "portable/zbd_explorer.prog.abap").read_text(encoding="utf-8")
    assert not re.search(r"\b(?:lcl_local_role_reader|lcl_local_role_policy|lcl_local_member_reader|lcl_local_member_policy|lif_membership_reader|lcl_local_assign_reader|lcl_local_assign_policy|lif_assignment_reader|zif_bd_assignment_reader|zbd_local_check|VIEW_AUTHORITY_CHECK)\b",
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
    membership = (SRC / "zcl_bd_local_member_reader.clas.abap").read_text(encoding="utf-8")
    membership_code = "\n".join(line.split('"', 1)[0] for line in membership.splitlines()).upper()
    assert not re.search(r"\b(CLIENT SPECIFIED|USING CLIENT|DESTINATION|INSERT|UPDATE|MODIFY|DELETE|COMMIT WORK)\b",
                         membership_code), "Unexpected membership write or remote access"
    ordered = ["=>CHECK_SCOPE(", "CAN_DISPLAY_ROLE( IS_QUERY-ANCHOR-ROLE_NAME )",
               "CHECK_MEMBERSHIP_TABLE( )", "SELECT AGR_NAME CHILD_AGR FROM AGR_AGRS",
               "CAN_DISPLAY_ROLE( LS_LINK-COMPOSITE_NAME )",
               "CAN_DISPLAY_ROLE( LS_LINK-MEMBER_NAME )", "RS_RESULT = ZCL_BD_LOCAL_MEMBER_POLICY=>VALIDATE_RESPONSE("]
    positions = [membership_code.index(token, membership_code.index("METHOD ZIF_BD_MEMBERSHIP_READER~READ_LINKS.")) for token in ordered]
    assert positions == sorted(positions) and len(set(positions)) == len(positions)
    assignment = (SRC / "zcl_bd_local_assign_reader.clas.abap").read_text(encoding="utf-8")
    assignment_code = "\n".join(line.split('"', 1)[0] for line in assignment.splitlines()).upper()
    assert not re.search(r"\b(CLIENT SPECIFIED|USING CLIENT|DESTINATION|INSERT|UPDATE|MODIFY|DELETE|COMMIT WORK)\b",
                         assignment_code), "Unexpected assignment write or remote access"
    ordered = ["=>CHECK_SCOPE(", "AUTHORITY-CHECK OBJECT 'S_USER_AGR'",
               "CHECK_TABLE( 'AGR_USERS' )", "CHECK_TABLE( 'USR02' )",
               "SELECT SINGLE CLASS FROM USR02", "AUTHORITY-CHECK OBJECT 'S_USER_GRP'",
               "SELECT AGR_NAME UNAME FROM_DAT TO_DAT COL_FLAG ORG_FLAG EXCLUDE",
               "RS_RESULT = ZCL_BD_LOCAL_ASSIGN_POLICY=>MAP_ROWS("]
    positions = [assignment_code.index(token, assignment_code.index("METHOD ZIF_BD_ASSIGNMENT_READER~READ_ASSIGNMENTS.")) for token in ordered]
    assert positions == sorted(positions) and len(set(positions)) == len(positions)
    assert assignment_code.count("SELECT ") == 2, "Unexpected additional data lookup"
    for file in [ROOT / ".abapgit.xml", *SRC.glob("*.xml")]:
        ET.parse(file)
    print(f"Validated {len(modules)} global classes, {len(interfaces)} interfaces and {len(actual_tests)} test includes.")


if __name__ == "__main__":
    main()
