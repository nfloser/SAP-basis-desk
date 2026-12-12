"""Regression checks for the manual SAP sandbox package."""
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile

from package_local_sandbox import ROOT, package


class SandboxPackageTest(unittest.TestCase):
    def test_archive_has_local_entry_and_its_production_dependencies_only(self):
        with TemporaryDirectory() as temp:
            path = Path(temp, "local-reader.zip")
            package(path, "example-revision")

            with ZipFile(path) as archive:
                files = set(archive.namelist())
                production = {
                    file for file in files
                    if file.startswith("src/") and file.count(".") == 2 and file.endswith(".abap")
                }
                self.assertEqual(15, len(production))
                self.assertIn("src/zbd_local_check.prog.abap", production)
                self.assertIn("src/zcl_bd_local_member_reader.clas.abap", production)
                self.assertIn("src/zcl_bd_role_compare.clas.abap", production)
                self.assertNotIn("src/zbd_explorer.prog.abap", files)
                self.assertNotIn("src/zcl_bd_gui_explorer.clas.abap", files)
                self.assertNotIn(".abapgit.xml", files)

                guide = archive.read("INSTALL.md").decode()
                probe = "sandbox/zbd_local_ddic_check.prog.abap"
                self.assertIn(f"[ZBD_LOCAL_DDIC_CHECK]({probe})", guide)
                self.assertEqual((ROOT / probe).read_bytes(), archive.read(probe))
                self.assertIn("example-revision", guide)
                self.assertIn("| P_CMP | Compare parent composites |", guide)
                self.assertLess(guide.index("ZIF_BD_TYPES"), guide.index("ZBD_LOCAL_CHECK"))
                for file in production:
                    self.assertEqual((ROOT / file).read_bytes(), archive.read(file))

    def test_archive_includes_only_self_contained_native_tests(self):
        with TemporaryDirectory() as temp:
            path = Path(temp, "local-reader.zip")
            package(path, "example-revision")
            with ZipFile(path) as archive:
                self.assertIn("src/zcl_bd_local_member_policy.clas.testclasses.abap", archive.namelist())
                self.assertNotIn("src/zcl_bd_role_compare.clas.testclasses.abap", archive.namelist())
