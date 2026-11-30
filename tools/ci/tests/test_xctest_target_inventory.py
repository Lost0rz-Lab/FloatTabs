"""FloatTabs V2 adoption: prove focused target unions without changing CI execution."""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
BASE = json.loads((ROOT / ".github/ci-capabilities.json").read_text())
INVENTORY = json.loads((ROOT / "tools/ci/xctest-target-inventory.json").read_text())


def matches(pattern, path):
    fragments = ["^"]
    while pattern:
        if pattern.startswith("**/"):
            fragments.append("(?:.*/)?")
            pattern = pattern[3:]
        elif pattern.startswith("**"):
            fragments.append(".*")
            pattern = pattern[2:]
        else:
            char, pattern = pattern[0], pattern[1:]
            fragments.append({"*": "[^/]*", "?": "[^/]"}.get(char, re.escape(char)))
    return bool(re.match("".join(fragments) + "$", path))


def targets(lane):
    return {arg.removeprefix("-only-testing:") for arg in lane["command"]
            if arg.startswith("-only-testing:")}


def old_targets(paths):
    return set().union(*(targets(lane) for lane in BASE["tests"]
                         if any(matches(p, path) for p in lane["paths"] for path in paths)))


def new_targets(paths):
    return set().union(*(set(group["targets"]) for group in INVENTORY["groups"]
                         if any(matches(p, path) for p in group["paths"] for path in paths)))


class TargetInventoryTests(unittest.TestCase):
    def test_unique_target_ownership_preserves_exact_triggers_and_depth(self):
        expected = {}
        for lane in BASE["tests"]:
            for target in targets(lane):
                entry = expected.setdefault(target, {"paths": set(), "lanes": set(), "tier": "V0"})
                entry["paths"].update(lane["paths"])
                entry["lanes"].add(lane["id"])
                entry["tier"] = max(entry["tier"], lane["tier"])
        actual = {}
        for group in INVENTORY["groups"]:
            for target in group["targets"]:
                self.assertNotIn(target, actual)
                actual[target] = {"paths": set(group["paths"]),
                                  "lanes": set(group["source_lanes"]),
                                  "tier": group["tier"]}
        self.assertEqual(actual, expected)
        self.assertEqual(INVENTORY["independent_lanes"],
                         [lane["id"] for lane in BASE["tests"] if not targets(lane)])

    def test_every_current_product_path_preserves_target_union(self):
        for folder in ("FloatTabs", "FloatTabsTests", "FloatTabs.xcodeproj", "tools"):
            for path in (ROOT / folder).rglob("*"):
                if path.is_file():
                    rel = path.relative_to(ROOT).as_posix()
                    with self.subTest(path=rel):
                        self.assertEqual(new_targets([rel]), old_targets([rel]))

    def test_representative_cross_lane_changes_are_deduplicated_without_expansion(self):
        cases = (
            ["FloatTabs/App/AppCoordinator.swift"],
            ["FloatTabs/Web/WebViewFactory.swift"],
            ["FloatTabs/Web/ChatGPTResponseBridge.swift", "FloatTabs/UI/ExternalTabRail.swift"],
            ["FloatTabs/Persistence/UnreadResponseStore.swift", "FloatTabs/Tabs/TabStore.swift"],
            ["FloatTabsTests/WebAttentionLifecycleTests.swift",
             "FloatTabsTests/WebAttentionIndicatorTests.swift",
             "FloatTabsTests/GroupsAndBookmarksTests.swift"],
        )
        for paths in cases:
            with self.subTest(paths=paths):
                self.assertEqual(new_targets(paths), old_targets(paths))
                self.assertTrue(new_targets(paths))
        self.assertEqual(new_targets(["docs/unknown.md"]), set())


if __name__ == "__main__":
    unittest.main()
