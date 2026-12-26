"""Portable archive regression tests. Run with python3 -m unittest discover -s tools/market."""
import re
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from build import export_targets, godot, publish


class TestCompletion(unittest.TestCase):
    @patch("builtins.print")
    @patch("build.subprocess.run")
    def test_partial_or_failed_walk_is_not_a_pass(self, run, _print):
        for log in ("PASS title\n", "PASS title\nFAIL save\nLantern Ward failures: 0\n",
                    "PASS title\nLantern Ward failures: 1\n", "Lantern Ward failures: 0\n"):
            with self.subTest(log=log), self.assertRaises(RuntimeError):
                run.return_value.stdout = log
                godot(".", "-s", "tests/market/walk.gd")
        run.return_value.stdout = "PASS title\nLantern Ward failures: 0\n"
        godot(".", "-s", "tests/market/walk.gd")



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
            card = z.read("PLAYTEST.txt").decode()
            self.assertRegex(card, r"Build web-[a-f0-9]{12}")
            self.assertIn("HTTP", card)
            self.assertNotIn("notes.txt", card)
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

    def test_release_has_player_guide_without_test_or_build_instructions(self):
        for name in ("index.js", "index.pck", "index.wasm", "index.html"):
            (self.fresh / name).write_text("<style></style>")
        publish(self.fresh, self.out, "web", release=True)
        with ZipFile(self.archive) as z:
            self.assertNotIn("PLAYTEST.txt", z.namelist())
            self.assertRegex(z.read("START-HERE.txt").decode(), r"Build web-[a-f0-9]{12}")
            guide = z.read("README.md").decode()
            self.assertNotIn("tools/market/build.py", guide)
            self.assertNotIn("PLAYTEST.txt", guide)
            self.assertIn("Save watch", guide)
            self.assertIn("## Beneath the bell", guide)

    def test_card_identifies_the_actual_executable(self):
        for target, binary in (("windows", "LanternWard.exe"), ("linux", "LanternWard.x86_64")):
            folder = self.fresh / target
            folder.mkdir()
            cards = []
            for payload in (b"first", b"first", b"changed"):
                (folder / binary).write_bytes(payload)
                publish(folder, self.out, target)
                with ZipFile(self.out / f"LanternWard-{target}.zip") as archive:
                    cards.append(archive.read("PLAYTEST.txt").decode())
            self.assertEqual(cards[0], cards[1])
            self.assertNotEqual(cards[1], cards[2])
            self.assertIn(binary, cards[0])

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
