"""Exercise the disposable server setup without a game installation."""

from pathlib import Path
import tempfile
import unittest

from scripts.prepare_versus_lab import prepare


class VersusLabTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root / "srcds_linux").touch()
        cfg = self.root / "left4dead2/cfg"
        cfg.mkdir(parents=True)
        self.server = cfg / "server.cfg"
        self.mod = cfg / "modsettings.cfg"
        self.backup = cfg / "modsettings.cfg.bak"
        self.stock = b"mat_bloom_scalefactor_scalar .5\r\n"
        self.mod.write_bytes(self.stock)

    def test_prepare_twice_preserves_original_and_custom_commands(self):
        tail = b"echo custom\r\n// mat_bloom_scalefactor_scalar .5\r\n"
        self.mod.write_bytes(self.stock + tail)
        prepare(self.root)
        prepare(self.root)
        self.assertEqual(self.backup.read_bytes(), self.stock + tail)
        self.assertEqual(self.mod.read_bytes(), b"// " + self.stock + tail)
        self.assertEqual(self.server.read_bytes(), b"sm_cvar mp_gamemode versus\n")

    def test_no_modsettings(self):
        self.mod.unlink()
        prepare(self.root)
        self.assertFalse(self.mod.exists())
        self.assertFalse(self.backup.exists())
        self.assertTrue(self.server.is_file())

    def test_preserve_local_files(self):
        for path in (self.server, self.backup):
            with self.subTest(path=path):
                path.write_bytes(b"custom")
                with self.assertRaises(ValueError):
                    prepare(self.root)
                self.assertEqual(path.read_bytes(), b"custom")
                self.assertEqual(self.mod.read_bytes(), self.stock)
                path.unlink()

    def test_protect_shared_modsettings(self):
        shared = self.root / "shared.cfg"
        shared.hardlink_to(self.mod)
        with self.assertRaisesRegex(ValueError, "private copy"):
            prepare(self.root)
        self.assertEqual(shared.read_bytes(), self.stock)
        self.assertFalse(self.backup.exists())
        self.assertFalse(self.server.exists())

    def test_reject_client_installation(self):
        (self.root / "srcds_linux").unlink()
        with self.assertRaises(ValueError):
            prepare(self.root)
        self.assertEqual(self.mod.read_bytes(), self.stock)
        self.assertFalse(self.server.exists())
