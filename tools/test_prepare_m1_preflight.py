"""Check the exact native preflight source and test scope delivered to users."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from prepare_m1_preflight import ROOT, prepare


class M1PreflightPackageTest(unittest.TestCase):
    def test_exact_sources_and_activation_order(self):
        order = (
            "zif_bd_types.intf.abap",
            "zif_bd_inventory.intf.abap",
            "zcl_bd_demo_provider.clas.abap",
            "zcl_bd_role_search.clas.abap",
            "zcl_bd_alv.clas.abap",
            "zbd_m1_probe.prog.abap",
        )
        test = "zcl_bd_role_search.clas.testclasses.abap"
        revision = "a" * 40
        with TemporaryDirectory() as temp:
            bundle = Path(temp, "preflight")
            prepare(bundle, revision)
            sources = bundle / "src"
            self.assertEqual({*order, test}, {file.name for file in sources.glob("*.abap")})
            for name in (*order, test):
                folder = "verification" if name.endswith(".prog.abap") else "src"
                self.assertEqual((ROOT / folder / name).read_bytes(), (sources / name).read_bytes())
            guide = (bundle / "INSTALL.md").read_text(encoding="utf-8")
            self.assertIn(f"/blob/{revision}/docs/m1-preflight.md", guide)
            self.assertIn("| P_SUITE | Run all search checks |", guide)
            for index, name in enumerate(order, 1):
                self.assertIn(f"{index}. [{name.split('.')[0].upper()}](src/{name})", guide)
