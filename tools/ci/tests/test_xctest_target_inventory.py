"""Permanent target routing regression checks, with the V2 catalog as authority."""
import unittest
from test_catalog_contract import CATALOG, selecting, targets

class TargetInventoryTests(unittest.TestCase):
    def test_shared_targets_have_one_owner(self):
        for klass in ("WebAttentionLifecycleTests", "WebAttentionIndicatorTests", "GroupsAndBookmarksTests"):
            token = "FloatTabsTests/" + klass
            self.assertEqual(sum(token in targets(l) for l in CATALOG["tests"]), 1)

    def test_cross_feature_routes_remain_selected(self):
        for path, lane in (("FloatTabs/App/AppCoordinator.swift", "xct-cross-feature"),
                           ("FloatTabs/Web/SlotLifecycleCoordinator.swift", "xct-runtime-attention"),
                           ("FloatTabs/Web/ChatGPTResponseBridge.swift", "xct-responses-ui")):
            self.assertIn(lane, selecting(path))

    def test_dependency_and_scheme_changes_select_all_targets(self):
        for path in ("FloatTabs.xcodeproj/xcshareddata/xcschemes/FloatTabs.xcscheme",
                     "FloatTabs.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"):
            chosen = set(selecting(path))
            self.assertTrue(all(l["id"] in chosen for l in CATALOG["tests"] if targets(l)))
