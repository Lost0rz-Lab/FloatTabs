"""Run the existing benchmark self-test and retirement assertions as real unittest cases."""
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SCRIPTS = ROOT / "tools/benchmark"

class BenchmarkChecks(unittest.TestCase):
    def test_script_syntax(self):
        for name in ("floattabs_benchmark.py", "floattabs_phase7_acceptance.py",
                     "floattabs_lifecycle_benchmark.py"):
            path = SCRIPTS / name
            with self.subTest(name=name):
                compile(path.read_bytes(), str(path), "exec")

    def test_benchmark_selftest(self):
        for name in ("floattabs_benchmark.py", "floattabs_phase7_acceptance.py"):
            with self.subTest(name=name):
                result = subprocess.run([sys.executable, "-B", str(SCRIPTS / name), "--self-test"],
                                        cwd=ROOT, capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn("self-test: PASS", result.stdout)

    def test_retired_lifecycle_entry(self):
        result = subprocess.run([sys.executable, "-B", str(SCRIPTS / "floattabs_lifecycle_benchmark.py")],
                                cwd=ROOT, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("RETIRED", result.stdout + result.stderr)
