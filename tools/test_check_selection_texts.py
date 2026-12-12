"""Regression cases for canonical program selection metadata."""
import unittest
from xml.etree import ElementTree as ET

from check_selection_texts import check_selection_texts


def metadata(*entries):
    root = ET.Element("TPOOL")
    for key, label in entries:
        item = ET.SubElement(root, "item")
        ET.SubElement(item, "ID").text = "S"
        ET.SubElement(item, "KEY").text = key
        ET.SubElement(item, "ENTRY").text = label
    return root


class CheckSelectionTextsTest(unittest.TestCase):
    def test_handles_chains_comments_and_quoted_defaults(self):
        source = """REPORT zbd_example.
Parameters: p_role TYPE string DEFAULT 'a,b.c"',
* p_removed TYPE c,
            p_mode AS CHECKBOX. " optional
  select-options s_scope FOR gv_scope.
"""
        texts = metadata(("P_ROLE", "Role"), ("P_MODE", "Mode"), ("S_SCOPE", "Scope"))
        self.assertEqual([], check_selection_texts(source, texts))

    def test_detects_missing_and_obsolete_keys(self):
        source = "PARAMETERS p_current TYPE c."
        texts = metadata(("P_OLD", "Old role"))
        self.assertEqual(
            ["missing labels: P_CURRENT", "obsolete labels: P_OLD"],
            check_selection_texts(source, texts),
        )

    def test_detects_empty_and_duplicate_labels(self):
        source = "PARAMETERS p_role TYPE c."
        texts = metadata(("P_ROLE", "Role"), ("P_ROLE", "  "))
        self.assertEqual(
            ["duplicate labels: P_ROLE", "empty labels: P_ROLE"],
            check_selection_texts(source, texts),
        )


if __name__ == "__main__":
    unittest.main()
