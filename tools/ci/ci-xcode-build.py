#!/usr/bin/env python3
"""Build-only Xcode obligations, with outputs outside the checkout."""
import argparse
from pathlib import Path
import platform
import subprocess
import sys
import tempfile

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("build-for-testing", "release"))
    args = parser.parse_args()
    if platform.system() != "Darwin" or platform.machine() != "arm64":
        parser.error("native ARM64 macOS required")
    with tempfile.TemporaryDirectory(prefix="floattabs-build-") as d:
        scratch = Path(d).resolve()
        if scratch.is_relative_to(Path.cwd().resolve()):
            parser.error("external build directory required")
        return subprocess.run(
            ["/usr/bin/xcodebuild", "-project", "FloatTabs.xcodeproj", "-scheme", "FloatTabs",
             "-configuration", "Release" if args.mode == "release" else "Debug",
             "-destination", "platform=macOS,arch=arm64", "-derivedDataPath", str(scratch),
             "CODE_SIGNING_ALLOWED=NO", "build" if args.mode == "release" else "build-for-testing"],
            check=False).returncode

if __name__ == "__main__":
    sys.exit(main())
