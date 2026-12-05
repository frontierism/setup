"""Installer safety checks using temporary homes; never install apps or change this Mac."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
COMPONENTS = ("provision", "dotfiles", "preferences")


class InstallerTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.directory = Path(temporary.name)
        # Both paths deliberately contain spaces.
        self.repo = self.directory / "test repo"
        self.home = self.directory / "test home"
        self.home.mkdir()
        for name in ("install.sh",):
            destination = self.repo / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / name, destination)
        self.env = {**os.environ, "HOME": str(self.home), "PATH": "/usr/bin:/bin"}

    def run_installer(self, *args, expected=0):
        result = subprocess.run(
            ["/bin/bash", str(self.repo / "install.sh"), *args],
            cwd=self.directory, env=self.env, capture_output=True, text=True, timeout=15,
        )
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def stub_components(self):
        log = self.directory / "calls"
        self.env["FRONTIERISM_TEST_LOG"] = str(log)
        for component in COMPONENTS:
            path = self.repo / component / "install.sh"
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(f'''#!/bin/sh
printf '%s:%s\\n' '{component}' "$*" >> "$FRONTIERISM_TEST_LOG"
test "${{FRONTIERISM_TEST_FAIL:-}}" != '{component}'
''')
            path.chmod(0o755)
        return log

    def test_check_continues_after_failure_and_checks_every_component(self):
        log = self.stub_components()
        self.env["FRONTIERISM_TEST_FAIL"] = "provision"
        self.run_installer("--check", expected=1)
        self.assertEqual(log.read_text().splitlines(), [f"{name}:--check" for name in COMPONENTS])

    def test_install_stops_before_later_changes_when_a_component_fails(self):
        log = self.stub_components()
        self.env["FRONTIERISM_TEST_FAIL"] = "dotfiles"
        self.run_installer(expected=1)
        self.assertEqual(log.read_text().splitlines(), ["provision:", "dotfiles:"])

    def test_install_runs_in_order_and_exposes_newly_installed_commands(self):
        log = self.stub_components()
        provision = self.repo / "provision/install.sh"
        provision.write_text(provision.read_text() + '''
mkdir -p "$HOME/.local/bin"
printf '#!/bin/sh\\nexit 0\\n' > "$HOME/.local/bin/frontierism-test-tool"
chmod +x "$HOME/.local/bin/frontierism-test-tool"
''')
        dotfiles = self.repo / "dotfiles/install.sh"
        dotfiles.write_text(dotfiles.read_text() + "\nfrontierism-test-tool\n")
        self.run_installer()
        self.assertEqual(log.read_text().splitlines(), [f"{name}:" for name in COMPONENTS])

    def test_invalid_arguments_fail_before_doing_any_work(self):
        log = self.stub_components()
        self.run_installer("--check", "--push", expected=2)
        self.assertFalse(log.exists())


if __name__ == "__main__":
    unittest.main()
