"""Portable archive regression tests. Run with python3 -m unittest discover -s tools/market."""
import re
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from build import export_targets, publish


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
            for license_name in ("OFL.txt", "EagleLake-OFL.txt", "Quintessential-OFL.txt",
                                 "imfellenglish-OFL.txt", "imfellenglishsc-OFL.txt"):
                self.assertIn(b"SIL OPEN FONT LICENSE", z.read(license_name))
            guide = z.read("README.md").decode()
            images = re.findall(r"!\[[^\]]*\]\(([^)]+)\)", guide)
            self.assertTrue(images)
            for name in images:
                self.assertEqual(Path(name).name, name)
                self.assertEqual(z.read(name), (self.old / name).read_bytes())
        self.assertEqual((self.old / "notes.txt").read_text(), "private")

    def test_failed_pack_walk_preserves_every_previous_target(self):
        previous = self.out / "LanternWard-linux.zip"
        previous.write_bytes(b"old linux")
        self.archive.write_bytes(b"old web")
        (self.old / "index.pck").write_bytes(b"old preview")

        def fake_export(stage, flag, key, output):
            path = Path(output)
            path.write_text("new")
            if key == "web":
                for suffix in [".js", ".pck", ".wasm"]:
                    path.with_suffix(suffix).write_text("new")

        def reject(pack):
            self.assertEqual(pack.read_text(), "new")
            self.assertNotEqual(pack.parent, self.old)
            raise RuntimeError("walk failed")

        with patch("build.godot", fake_export), patch("build.walk", reject):
            with self.assertRaisesRegex(RuntimeError, "walk failed"):
                export_targets(self.fresh, self.out, ["linux", "web"], test=True)
        self.assertEqual(previous.read_bytes(), b"old linux")
        self.assertEqual(self.archive.read_bytes(), b"old web")
        self.assertEqual((self.old / "index.pck").read_bytes(), b"old preview")

    def test_missing_last_target_keeps_earlier_archive(self):
        previous = self.out / "LanternWard-linux.zip"
        previous.write_bytes(b"old linux")

        def incomplete_export(stage, flag, key, output):
            if key == "linux":
                Path(output).write_bytes(b"new linux")

        with patch("build.godot", incomplete_export):
            with self.assertRaisesRegex(RuntimeError, "index.html"):
                export_targets(self.fresh, self.out, ["linux", "web"], test=False)
        self.assertEqual(previous.read_bytes(), b"old linux")
        self.assertFalse(self.archive.exists())

    def test_stale_wasm_cannot_mask_failed_export(self):
        self.archive.write_bytes(b"old")
        (self.old / "index.wasm").write_bytes(b"old")
        for name in ("index.js", "index.pck", "index.html"):
            (self.fresh / name).write_text("new")
        with self.assertRaisesRegex(RuntimeError, "index.wasm"):
            publish(self.fresh, self.out, "web")
        self.assertEqual(self.archive.read_bytes(), b"old")
        self.assertEqual((self.old / "index.wasm").read_bytes(), b"old")
