import unittest
from check_dependencies import references, verify_order, verify_portable, verify_demo_source


class DependencyChecks(unittest.TestCase):
    def test_correct_order(self):
        verify_order({"a": set(), "b": {"a"}}, ["a", "b"])

    def test_wrong_order(self):
        with self.assertRaises(ValueError):
            verify_order({"a": set(), "b": {"a"}}, ["b", "a"])

    def test_cycle(self):
        with self.assertRaises(ValueError):
            verify_order({"a": {"b"}, "b": {"a"}}, ["a", "b"])

    def test_unknown_dependency(self):
        with self.assertRaises(ValueError):
            verify_order({"a": {"missing"}}, ["a"])

    def test_duplicate_order(self):
        with self.assertRaises(ValueError):
            verify_order({"a": set()}, ["a", "a"])

    def test_references(self):
        self.assertEqual(references("DATA x TYPE REF TO ZCL_BD_TEST.\n* zif_bd_ignored"),
                         {"zcl_bd_test"})

    def test_static_submit_requires_installed_report(self):
        graph = {
            "zbd_explorer": references("SUBMIT zbd_local_check VIA SELECTION-SCREEN."),
            "zbd_local_check": set(),
        }
        with self.assertRaises(ValueError):
            verify_order(graph, ["zbd_explorer", "zbd_local_check"])
        verify_order(graph, ["zbd_local_check", "zbd_explorer"])

    def test_portable_report_cannot_submit_optional_report(self):
        with self.assertRaises(ValueError):
            verify_portable({"zbd_explorer": "SUBMIT zbd_local_check AND RETURN."},
                            {"zbd_local_check"})

    def test_optional_leak(self):
        with self.assertRaises(ValueError):
            verify_portable({"report": "DATA x TYPE REF TO zcl_bd_gui.",
                             "zcl_bd_gui": ""}, {"zcl_bd_gui"})

    def test_optional_module_can_reference_optional(self):
        verify_portable({"zcl_bd_gui": "DATA x TYPE REF TO zcl_bd_gui."}, {"zcl_bd_gui"})

    def test_optional_interface_leak(self):
        with self.assertRaises(ValueError):
            verify_portable({"report": "DATA x TYPE REF TO zif_bd_optional.",
                             "zif_bd_optional": "INTERFACE zif_bd_optional."},
                            {"zif_bd_optional"})

    def test_excluded_interface_dependency(self):
        verify_portable({"zif_bd_optional": "DATA x TYPE REF TO zcl_bd_optional.",
                         "zcl_bd_optional": ""},
                        {"zif_bd_optional", "zcl_bd_optional"})

    def test_demo_sql_rejected(self):
        with self.assertRaises(ValueError):
            verify_demo_source("bad", "  SELECT * FROM agr_define INTO TABLE lt_roles.")

    def test_demo_popup_allowed(self):
        verify_demo_source("ok", "  CALL FUNCTION 'POPUP_GET_VALUES'.")

    def test_demo_selection_and_internal_tables_allowed(self):
        verify_demo_source("ok", "SELECT-OPTIONS s_scope FOR gv_scope.\nDELETE lt_items INDEX 1.")

    def test_demo_dynamic_function_rejected(self):
        with self.assertRaises(ValueError):
            verify_demo_source("bad", "CALL FUNCTION lv_name.")

    def test_demo_rfc_rejected(self):
        with self.assertRaises(ValueError):
            verify_demo_source("bad", "CALL FUNCTION 'RFC_READ_TABLE' DESTINATION lv_dest.")


if __name__ == "__main__":
    unittest.main()
