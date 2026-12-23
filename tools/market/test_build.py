"""Portable archive regression tests. Run with python3 -m unittest discover -s tools/market."""
import re
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile

from build import publish


class PortableBuildTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.fresh = Path(tmp.name) / "export"
        self.fresh.mkdir()
        self.out = Path(tmp.name) / "builds"
        self.old = self.out / "web"
        self.old.mkdir(parents=True)
        self.archive = self.out / "LanternWard-web.zip"

    def test_only_current_files_and_offline_guide_are_packaged(self):
        (self.old / "notes.txt").write_text("private")
        for name in ("index.js", "index.pck", "index.wasm", "index.html"):
            (self.fresh / name).write_text("<style></style>")
        publish(self.fresh, self.out, "web")
        with ZipFile(self.archive) as z:
            self.assertNotIn("notes.txt", z.namelist())
            self.assertIn(b"Lantern Ward", z.read("index.html"))
            guide = z.read("README.md").decode()
            images = re.findall(r"!\[[^\]]*\]\(([^)]+)\)", guide)
            self.assertTrue(images)
            for name in images:
                self.assertEqual(Path(name).name, name)
                self.assertEqual(z.read(name), (self.old / name).read_bytes())
        self.assertEqual((self.old / "notes.txt").read_text(), "private")

    def test_stale_wasm_cannot_mask_failed_export(self):
        self.archive.write_bytes(b"old")
        (self.old / "index.wasm").write_bytes(b"old")
        for name in ("index.js", "index.pck", "index.html"):
            (self.fresh / name).write_text("new")
        with self.assertRaisesRegex(RuntimeError, "index.wasm"):
            publish(self.fresh, self.out, "web")
        self.assertEqual(self.archive.read_bytes(), b"old")
        self.assertEqual((self.old / "index.wasm").read_bytes(), b"old")
