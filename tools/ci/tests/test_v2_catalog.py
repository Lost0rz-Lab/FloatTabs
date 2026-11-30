"""Candidate V2 catalog acceptance against the reviewed target inventory."""
import json
import subprocess
import unittest
from html.parser import HTMLParser
from pathlib import Path

from test_catalog_contract import route_matches
from test_xctest_target_inventory import old_targets

ROOT = Path(__file__).resolve().parents[3]
CATALOG = json.loads((ROOT / ".github/ci-capabilities-v2.json").read_text())
INVENTORY = json.loads((ROOT / "tools/ci/xctest-target-inventory.json").read_text())
OLD = json.loads((ROOT / ".github/ci-capabilities.json").read_text())


def select(path):
    return [lane for lane in CATALOG["tests"]
            if any(route_matches(pattern, path) for pattern in lane["paths"])]


def focused(lane):
    args = lane["command"]
    return {args[i + 1] for i, arg in enumerate(args[:-1]) if arg == "--only-testing"}


class LocalLinks(HTMLParser):
    def __init__(self):
        super().__init__()
        self.paths = []
    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key in ("src", "href") and value and value.startswith("/") and not value.startswith("//"):
                self.paths.append(value.split("?", 1)[0].split("#", 1)[0].lstrip("/"))


class V2CatalogTests(unittest.TestCase):
    def test_focused_recipes_preserve_target_ownership_triggers_and_depth(self):
        expected = {group["source_lanes"][0] if len(group["source_lanes"]) == 1
                    else "-".join(group["source_lanes"]): group for group in INVENTORY["groups"]}
        observed = {}
        seen = set()
        self.assertEqual(CATALOG["contract"], "EG_CI_CAPABILITIES_V2")
        self.assertEqual(CATALOG["mode"], "lightweight")
        for lane in CATALOG["tests"]:
            self.assertEqual(lane["runner"], ["macos-26"])
            if not focused(lane):
                continue
            self.assertEqual(lane["command"][:8], ["python3", "-I", "-B",
                "tools/ci/ci-xcode-junit.py", "--project", "FloatTabs.xcodeproj", "--scheme", "FloatTabs"])
            self.assertFalse(seen & focused(lane))
            seen.update(focused(lane))
            observed[lane["id"]] = lane
        self.assertEqual(set(observed), set(expected))
        for name, group in expected.items():
            self.assertEqual(focused(observed[name]), set(group["targets"]))
            self.assertEqual(set(observed[name]["paths"]), set(group["paths"]))
            self.assertEqual(observed[name]["tier"], group["tier"])
        self.assertEqual(len(seen), 48)

    def test_every_tracked_path_preserves_focused_target_union(self):
        paths = subprocess.check_output(["git", "-C", str(ROOT), "ls-files", "-z"]).decode().split("\0")
        for path in filter(None, paths):
            with self.subTest(path=path):
                self.assertEqual(set().union(*(focused(lane) for lane in select(path))), old_targets([path]))

    def test_independent_obligations_preserved_without_duplicate_resource_suite(self):
        lanes = {lane["id"]: lane for lane in CATALOG["tests"]}
        for old in OLD["tests"]:
            if old["id"] in INVENTORY["independent_lanes"]:
                self.assertTrue(set(old["paths"]) <= set(lanes[old["id"]]["paths"]))
        self.assertEqual(lanes["swift-build"]["tier"], "V0")
        self.assertEqual(lanes["swift-build"]["command"][-1], "build-for-testing")
        self.assertEqual(lanes["swift-integration"]["tier"], "V3")
        self.assertEqual(lanes["swift-integration"]["command"][-1], "--full")
        self.assertEqual(lanes["swift-integration"]["setup"][0][-1], "release")
        self.assertNotIn("test_resource_contract.py", lanes["ci-contracts"]["command"])
        self.assertIn("test_resource_contract.py", lanes["app-resources"]["command"])
        self.assertEqual(lanes["benchmark-selftest"]["command"][-1], "benchmark_checks.py")

    def test_manual_fixture_local_assets_exist(self):
        fixtures = ROOT / "docs/validation/fixtures"
        for name in ("Stage4FileInteractionTest.html", "Stage4NavigationTest.html"):
            parser = LocalLinks()
            parser.feed((fixtures / name).read_text(encoding="utf-8"))
            self.assertTrue(parser.paths)
            for path in parser.paths:
                with self.subTest(page=name, path=path):
                    target = (fixtures / path).resolve()
                    self.assertTrue(target.is_relative_to(fixtures))
                    self.assertTrue(target.is_file())
                    self.assertGreater(target.stat().st_size, 0)


if __name__ == "__main__":
    unittest.main()
