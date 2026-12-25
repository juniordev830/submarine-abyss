from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zipfile

from tools.build_source_release import FILES, build


class PackageTests(unittest.TestCase):
    def test_reproducible_source_package(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            first = root / "first.zip"
            second = root / "second.zip"
            build(first)
            build(second)
            original = first.read_bytes()
            self.assertEqual(original, second.read_bytes())
            with self.assertRaises(FileExistsError):
                build(first)
            self.assertEqual(original, first.read_bytes())
            with zipfile.ZipFile(first) as archive:
                self.assertEqual(archive.namelist(), sorted(FILES))
                self.assertIsNone(archive.testzip())
                archive.extractall(root / "source")
            result = subprocess.run(
                [sys.executable, "core.py"], cwd=root / "source", check=True,
                capture_output=True, text=True, timeout=5,
            )
            self.assertEqual(result.stdout.strip(), "Mission completed: True")
