import json
import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
CATALOG = json.loads((ROOT / ".github/ci-capabilities-v2.json").read_text(encoding="utf-8"))


def route_matches(pattern, path):
    """Mirror Governance ci-router.py path matching: * never crosses a slash."""
    fragments = ["^"]
    index = 0
    while index < len(pattern):
        if pattern.startswith("**/", index):
            fragments.append("(?:.*/)?")
            index += 3
        elif pattern.startswith("**", index):
            fragments.append(".*")
            index += 2
        elif pattern[index] == "*":
            fragments.append("[^/]*")
            index += 1
        elif pattern[index] == "?":
            fragments.append("[^/]")
            index += 1
        else:
            fragments.append(re.escape(pattern[index]))
            index += 1
    return bool(re.match("".join(fragments) + "$", path))


def selecting(path):
    return [
        entry["id"]
        for entry in CATALOG["tests"]
        if any(route_matches(pattern, path) for pattern in entry["paths"])
    ]


def targets(lane):
    cmd = lane["command"]
    return {cmd[i + 1] for i, arg in enumerate(cmd) if arg == "--only-testing"}


class FloatTabsCapabilityContractTests(unittest.TestCase):
    def test_native_catalog_and_host(self):
        self.assertEqual(CATALOG["contract"], "EG_CI_CAPABILITIES_V2")
        self.assertEqual(CATALOG["mode"], "lightweight")
        for lane in CATALOG["tests"]:
            self.assertEqual(lane["runner"], ["macos-26"])
            self.assertFalse(lane.get("fork_safe", False))

    def test_all_current_product_files_are_routed(self):
        for directory in ("FloatTabs", "FloatTabsTests"):
            for file in (ROOT / directory).rglob("*"):
                if file.is_file():
                    rel = file.relative_to(ROOT).as_posix()
                    self.assertTrue(selecting(rel), rel)

    def test_focused_changes_do_not_run_all_xctests(self):
        self.assertEqual(set(selecting("FloatTabs/Web/ChatGPTAttentionBridge.swift")),
                         {"xct-runtime-attention", "xct-attention"})
        self.assertEqual(selecting("FloatTabs/Storage/WebsiteCacheCleanupService.swift"), ["xct-storage"])
        self.assertEqual(selecting("FloatTabs/Diagnostics/RuntimeDiagnostics.swift"), ["xct-diagnostics"])
        self.assertNotIn("swift-release-build", selecting("FloatTabs.xcodeproj/project.pbxproj"))
        self.assertIn("swift-build", selecting("FloatTabs.xcodeproj/project.pbxproj"))
        self.assertIn("swift-build", selecting("tools/release/build_dmg.sh"))

    def test_test_file_changes_cover_all_defined_classes(self):
        for file in (ROOT / "FloatTabsTests").rglob("*.swift"):
            rel = file.relative_to(ROOT).as_posix()
            expected = {"FloatTabsTests/" + c for c in re.findall(r"\bclass\s+(\w+)\s*:\s*XCTestCase\b", file.read_text())}
            actual = set().union(*(targets(lane) for lane in CATALOG["tests"] if lane["id"] in selecting(rel)))
            self.assertTrue(expected <= actual, rel)

    def test_unique_targets_cover_actual_suite(self):
        expected = {"FloatTabsTests/" + c for p in (ROOT / "FloatTabsTests").rglob("*.swift") for c in re.findall(r"\bclass\s+(\w+)\s*:\s*XCTestCase\b", p.read_text())}
        actual = [t for lane in CATALOG["tests"] for t in targets(lane)]
        self.assertEqual(set(actual), expected)
        self.assertEqual(len(actual), len(expected))

    def test_native_build_is_command_evidence(self):
        lanes = {l["id"]: l for l in CATALOG["tests"]}
        for key in ("swift-build", "swift-release-build", "benchmark-selftest"):
            self.assertEqual(lanes[key]["evidence_kind"], "command")
        self.assertIn("build-for-testing", lanes["swift-build"]["command"][-1])
        self.assertEqual(set(selecting("FloatTabs/Info.plist")), {"swift-build", "app-resources"})
        self.assertEqual(selecting("FloatTabsTests/Nested/BrowserProfileAddTests.swift"), [])
