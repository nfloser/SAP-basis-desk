"""Stage the same synthetic M1 source bundle for the parser and SAP tester."""
import argparse
from pathlib import Path
import shutil
from xml.etree import ElementTree as ET

from check_dependencies import ROOT, references, verify_demo_source, verify_order
from check_selection_texts import check_selection_texts

# Five canonical globals and the separate native diagnostic, in activation order.
SOURCES = (
    "src/zif_bd_types.intf.abap",
    "src/zif_bd_inventory.intf.abap",
    "src/zcl_bd_demo_provider.clas.abap",
    "src/zcl_bd_role_search.clas.abap",
    "src/zcl_bd_alv.clas.abap",
    "verification/zbd_m1_probe.prog.abap",
)
TEST_INCLUDE = "src/zcl_bd_role_search.clas.testclasses.abap"


def prepare(destination, revision):
    sources = [ROOT / file for file in SOURCES]
    order = [file.name.split(".", 1)[0] for file in sources]
    graph = {}
    for name, file in zip(order, sources):
        code = file.read_text(encoding="utf-8")
        verify_demo_source(name, code)
        graph[name] = references(code) - {name}
    verify_order(graph, order)

    probe = sources[-1]
    metadata = ET.parse(probe.with_suffix(".xml"))
    problems = check_selection_texts(probe.read_text(encoding="utf-8"), metadata)
    if problems:
        raise ValueError(f"{probe.name}: {', '.join(problems)}")
    labels = "\n".join(
        f"| {item.findtext('KEY')} | {item.findtext('ENTRY')} |"
        for item in metadata.findall(".//TPOOL/item") if item.findtext("ID") == "S"
    )

    test = ROOT / TEST_INCLUDE
    foreign = references(test.read_text(encoding="utf-8")) - graph.keys()
    if foreign:
        raise ValueError(f"{test.name}: dependency outside the preflight: {sorted(foreign)}")

    source_dir = destination / "src"
    source_dir.mkdir(parents=True)
    metadata = [file.with_suffix(".xml") for file in sources]
    for file in [*sources, *metadata, test]:
        shutil.copyfile(file, source_dir / file.name)
    shutil.copyfile(ROOT / "abaplint.json", destination / "abaplint.json")

    ordered_links = "\n".join(
        f"{index}. [{name.upper()}](src/{file.name})"
        for index, (name, file) in enumerate(zip(order, sources), 1)
    )
    runbook = f"https://github.com/nfloser/SAP-basis-desk/blob/{revision}/docs/m1-preflight.md"
    (destination / "INSTALL.md").write_text(
        f"""# BasisDesk M1 native preflight

Source revision `{revision}`. CI prepares and parses this diagnostic; SAP results are pending.

Use an approved sandbox package. Create or reuse these five global objects in SE24/SE80, then create the diagnostic report in SE38. Reuse an existing object only after checking its revision. Install and activate the ABAP source in this order.

{ordered_links}

Add the [role-search test include](src/{test.name}) after the globals are active. Run ABAP Unit for ZCL_BD_ROLE_SEARCH and record the actual counts. The expected count is four passed.

If entered manually, maintain the probe's selection texts in SE80, then save and activate.

| Field | Selection text |
| --- | --- |
{labels}

Run ZBD_M1_PROBE in SE38 with **Run all search checks** (P_SUITE). Expect five passing checks with row counts 5, 3, 1, 0 and 0. Then use **List all synthetic roles** (P_ALL) to verify SALV displays the five rows and that Back and re-execution work. The [pinned M1 runbook]({runbook}) contains the complete test and evidence template.
""",
        encoding="utf-8",
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--revision", required=True)
    args = parser.parse_args()
    prepare(args.destination, args.revision)
