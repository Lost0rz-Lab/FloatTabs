"""Permanent native report and execution-boundary contracts (accepted lane filename)."""
import unittest
from pathlib import Path
from test_catalog_contract import ROOT, CATALOG, targets

class NativeCatalogBootstrapTests(unittest.TestCase):
    def test_native_adapters_present(self):
        for file in ("ci-xcode-junit.py", "ci-unittest-junit.py"):
            self.assertTrue((ROOT / "tools/ci" / file).is_file())

    def test_only_native_report_adapter_for_xctests(self):
        for lane in CATALOG["tests"]:
            if targets(lane):
                self.assertEqual(lane["command"][:4], ["python3", "-I", "-B", "tools/ci/ci-xcode-junit.py"])

    def test_no_parallel_catalog_or_bootstrap_workflow(self):
        for path in (".github/ci-capabilities.json", ".github/workflows/ci-v2-catalog-bootstrap.yml", "tools/ci/xctest-target-inventory.json"):
            self.assertFalse((ROOT / path).exists(), path)
