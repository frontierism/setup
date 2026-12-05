"""Test editor discovery and the integrations affected by the Grok Build rename."""

import json
from pathlib import Path
import plistlib
import tempfile
import unittest

from editor import editor_targets, find_editor


class EditorTargetsTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        root = Path(directory.name)
        self.directories = (root / "Applications", root / "home/Applications")
        self.wanted = json.loads(Path(__file__).with_name("editor.json").read_text())

    def bundle(self, name, schemes=("cursor",)):
        app = self.directories[0] / name
        for name in ("MacOS/Cursor", "Resources/app/out/cli.js"):
            path = app / "Contents" / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
        info = {"CFBundleIdentifier": self.wanted["bundle_id"],
                "CFBundleURLTypes": [{"CFBundleURLSchemes": list(schemes)}]}
        (app / "Contents/Info.plist").write_bytes(plistlib.dumps(info))
        return app

    def targets(self):
        app, info = find_editor(self.wanted["bundle_id"], self.directories)
        return editor_targets(self.wanted, app, info, self.directories)

    def test_homebrew_bundle_keeps_all_existing_integration_values(self):
        self.bundle("Cursor.app")
        self.assertEqual(self.targets(), (self.wanted["codex"], "cursor", None, []))

    def test_branded_bundle_can_satisfy_codex_desktop_with_a_symlink(self):
        app = self.bundle("Grok Build.app")
        codex, claude, alias, blocked = self.targets()
        self.assertEqual(alias, self.directories[1] / "Cursor.app")
        self.assertEqual((codex, claude, blocked), (self.wanted["codex"], "cursor", []))
        alias.parent.mkdir(parents=True)
        alias.symlink_to(app, target_is_directory=True)
        self.assertEqual(self.targets(), (codex, claude, None, []))

    def test_a_second_cursor_install_blocks_only_the_codex_desktop_target(self):
        self.bundle("Grok Build.app")
        self.bundle("Cursor.app")
        codex, claude, alias, blocked = self.targets()
        self.assertNotIn("desktop.open-in-target-preferences", codex)
        self.assertEqual(codex["file_opener"], "cursor")
        self.assertEqual(claude, "cursor")
        self.assertIsNone(alias)
        self.assertIn("different editor", blocked[0])

    def test_missing_url_scheme_does_not_prevent_other_codex_settings(self):
        self.bundle("Grok Build.app", schemes=("grok-build",))
        codex, claude, alias, blocked = self.targets()
        self.assertEqual(codex, {key: value for key, value in self.wanted["codex"].items()
                                if key != "file_opener"})
        self.assertIsNone(claude)
        self.assertIsNotNone(alias)
        self.assertEqual(len(blocked), 2)


if __name__ == "__main__":
    unittest.main()
