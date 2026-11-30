import json
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
CI = (ROOT / ".github/workflows/macos-ci.yml").read_text()
CAT = json.loads((ROOT / ".github/ci-capabilities-v2.json").read_text())

class GovernedCIWorkflowContractTests(unittest.TestCase):
    def test_single_pinned_native_caller(self):
        for event in ("pull_request", "push", "workflow_dispatch"):
            self.assertIn("  " + event + ":", CI)
        self.assertIn("uses: Lost0rz-Lab/Engineering-Governance/.github/workflows/ci-v2-reusable.yml@11f95e02bd14250e0f4dea80d7a78c8510f2f6e5", CI)
        self.assertIn("hosted_runner: macos-26", CI)
        self.assertIn("github.event_name == 'push'", CI)
        self.assertIn("github.event.pull_request.draft == false", CI)
        for obsolete in ("push_route:", "push_execute:", "push_result:", "ci-router-reusable.yml", "xcodebuild", "self-hosted"):
            self.assertNotIn(obsolete, CI)

    def test_required_check_and_fork_behavior(self):
        self.assertIn("name: Build & Test (Apple Silicon arm64)", CI)
        self.assertIn("needs: governed", CI)
        self.assertIn("if: always() && github.event_name == 'pull_request'", CI)
        self.assertIn('if [[ "$GOVERNED_RESULT" != "success" ]]; then', CI)
        self.assertIn("FORK_PLAN_ONLY / PRODUCT_TESTS_NOT_RUN", CI)
        self.assertIn("DRAFT_DEFERRED / PRODUCT_TESTS_NOT_RUN", CI)

    def test_explicit_manual_scope_and_release_separation(self):
        self.assertIn("default: none", CI)
        self.assertIn("comparison_base:", CI)
        self.assertIn("focused_test:", CI)
        for filename in ("qa-dmg.yml", "benchmark-tool-ci.yml"):
            header = (ROOT / ".github/workflows" / filename).read_text().split("jobs:", 1)[0]
            self.assertIn("  workflow_dispatch:", header)
            self.assertNotIn("  pull_request:", header)
            self.assertNotIn("  push:", header)
        self.assertEqual(subprocess.run(["bash", "-n", str(ROOT / "tools/release/build_dmg.sh")]).returncode, 0)
        self.assertIn("tools/benchmark/**", json.dumps(CAT))
