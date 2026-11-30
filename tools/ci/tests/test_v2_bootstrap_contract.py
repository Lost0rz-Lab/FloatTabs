"""Bootstrap evidence only; production V1 caller remains unchanged."""
import json
import unittest
from pathlib import Path
from test_catalog_contract import route_matches

ROOT = Path(__file__).resolve().parents[3]
CAT = json.loads((ROOT / ".github/ci-capabilities-v2.json").read_text())
INV = json.loads((ROOT / "tools/ci/xctest-target-inventory.json").read_text())

class NativeCatalogBootstrapTests(unittest.TestCase):
    def test_unique_xctest_ownership_and_inventory_equivalence(self):
        expected = {t for group in INV["groups"] for t in group["targets"]}
        targets = []
        for lane in CAT["tests"]:
            self.assertEqual(lane["runner"], ["macos-26"])
            cmd = lane["command"]
            targets.extend(cmd[i + 1] for i, arg in enumerate(cmd) if arg == "--only-testing")
        self.assertEqual(set(targets), expected)
        self.assertEqual(len(targets), len(expected))

    def test_existing_path_target_union_is_preserved(self):
        for folder in ("FloatTabs", "FloatTabsTests"):
            for p in (ROOT / folder).rglob("*"):
                if not p.is_file():
                    continue
                rel = p.relative_to(ROOT).as_posix()
                expected = {t for group in INV["groups"] if any(route_matches(g, rel) for g in group["paths"]) for t in group["targets"]}
                actual = {lane["command"][i + 1] for lane in CAT["tests"] if any(route_matches(g, rel) for g in lane["paths"]) for i, arg in enumerate(lane["command"]) if arg == "--only-testing"}
                self.assertEqual(actual, expected, rel)

    def test_bootstrap_does_not_change_release_or_native_test_authority(self):
        self.assertEqual(CAT["contract"], "EG_CI_CAPABILITIES_V2")
        self.assertEqual(CAT["mode"], "lightweight")
        self.assertTrue(all(not lane.get("fork_safe") for lane in CAT["tests"]))
        self.assertTrue((ROOT / "tools/ci/ci-xcode-junit.py").is_file())
