"""Package the canonical ZBD_LOCAL_CHECK sources for manual sandbox installation."""
import argparse
from pathlib import Path
import re
from xml.etree import ElementTree as ET
from zipfile import ZIP_DEFLATED, ZipFile

from check_dependencies import ROOT, SRC, references, verify_order

ENTRY = "zbd_local_check"
DDIC_CHECK = ROOT / "sandbox/zbd_local_ddic_check.prog.abap"


def package(output, revision):
    sources = {
        file.name.split(".")[0]: file
        for pattern in ("*.clas.abap", "*.intf.abap", "*.prog.abap")
        for file in SRC.glob(pattern)
    }
    graph = {}
    pending = {ENTRY}
    while pending:
        name = pending.pop()
        if name not in sources:
            raise ValueError(f"{name}: missing canonical sandbox dependency")
        graph[name] = references(sources[name].read_text(encoding="utf-8")) - {name}
        pending.update(graph[name] - graph.keys())

    catalog = (ROOT / "docs/install-order.md").read_text(encoding="utf-8")
    order = [name.lower() for name in re.findall(r"^\d+\. `(\w+)`", catalog, re.M)
             if name.lower() in graph]
    verify_order(graph, order)

    test_files = []
    skipped_tests = []
    for name in order:
        test = SRC / f"{name}.clas.testclasses.abap"
        if test.exists():
            if references(test.read_text(encoding="utf-8")) <= graph.keys():
                test_files.append(test)
            else:
                skipped_tests.append(name.upper())

    program_metadata = ET.parse(sources[ENTRY].with_suffix(".xml"))
    guide = [
        "# BasisDesk local reader sandbox package",
        "",
        f"Source revision `{revision}`. Use one revision for all files.",
        "",
        "To check field availability before installation, create and activate the optional "
        "[ZBD_LOCAL_DDIC_CHECK](sandbox/zbd_local_ddic_check.prog.abap) report in SE38, "
        "then execute it. It inspects active DDIC field names. Record any reported "
        "findings and verify them in SE11 before proceeding. SAP activation, data semantics "
        "and authorization still require the tests below.",
        "",
        "Use an approved sandbox package. Create or reuse these global interfaces "
        "and classes in SE24/SE80, then activate the report in SE38. Reuse an existing "
        "object only after checking its revision. Install production sources in this order.",
        "",
    ]
    for index, name in enumerate(order, 1):
        path = sources[name].relative_to(ROOT).as_posix()
        guide.append(f"{index}. [{name.upper()}]({path})")

    guide += [
        "",
        "After activating those objects, add the included ABAP Unit class test sources "
        "and run them in SAP.",
    ]
    if skipped_tests:
        guide.append("The full package is needed for additional tests of "
                     + ", ".join(skipped_tests) + ".")
    guide += [
        "",
        "For the report, maintain these selection texts in SE80, then save and activate.",
        "",
        "| Field | Selection text |",
        "| --- | --- |",
    ]
    for entry in program_metadata.findall(".//TPOOL/item"):
        if entry.findtext("ID") == "S":
            key = entry.findtext("KEY")
            label = entry.findtext("ENTRY").replace("|", r"\|")
            guide.append(f"| {key} | {label} |")

    guide += [
        "",
        "In SE38 run ZBD_LOCAL_CHECK and select the parent-comparison option (P_CMP). "
        "Enter two distinct single roles in the current client. Verify the common "
        "and one-sided parents against the approved reference display, then swap "
        "the inputs. Verify authorized empty results and denial of the second role "
        "separately. A denied comparison must display no partial rows.",
        "",
        "Record the commit, SAP_BASIS and GUI versions, activation outcome, actual "
        "ABAP Unit counts and redacted results. This source package is for manual "
        "installation. SAP activation and authorization checks still require native acceptance.",
        "",
    ]
    with ZipFile(output, "w", ZIP_DEFLATED) as archive:
        archive.writestr("INSTALL.md", "\n".join(guide))
        for path in [DDIC_CHECK, *(sources[name] for name in order), *test_files]:
            archive.writestr(path.relative_to(ROOT).as_posix(), path.read_bytes())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--revision", required=True)
    args = parser.parse_args()
    package(args.output, args.revision)
