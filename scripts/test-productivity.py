"""Filesystem tests for the offline Productivity Hub."""
from copy import deepcopy
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "modules/productivity"))
from storage import Store, read


class StorageTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.store = Store(self.root / "productivity")
        self.addCleanup(self.store.lock.close)
        self.data = {"version": 1, "notes": [
            dict(id="1", title="Pagsamba", category="Church", body="**Café**\n🎶", pinned=True)
        ], "tasks": [
            dict(id="2", title="Plan", category="Projects", body="", priority="High",
                 due="2028-02-29", reminder="2028-02-29 12:00", completed="", sent="")
        ]}
        self.store.handle(dict(op="save", data=self.data))

    def test_roundtrip(self):
        path = self.root / "my archive.json"
        self.store.handle(dict(op="export", path=str(path)))
        self.assertEqual(path.stat().st_mode & 0o777, 0o600)
        empty = dict(version=1, notes=[], tasks=[])
        self.store.handle(dict(op="save", data=empty))
        self.store.handle(dict(op="import", path=str(path)))
        self.assertEqual(read(self.store.path), self.data)
        self.assertEqual(read(next(self.store.path.parent.glob("backup*.json"))), empty)
        name = self.store.handle(dict(op="backup"))["message"]
        self.assertEqual(read(self.store.path.parent / name), self.data)

    def test_reject_invalid_imports(self):
        path = self.root / "bad.json"
        for key, value in [("due", "2027-02-29"), ("id", "1"), ("category", "unknown"), ("sent", 3)]:
            data = deepcopy(self.data)
            data["tasks"][0][key] = value
            path.write_text(json.dumps(data))
            with self.assertRaises(ValueError):
                self.store.handle(dict(op="import", path=str(path)))
        for raw in ["{", '{"version": 2, "notes": [], "tasks": []}']:
            path.write_text(raw)
            with self.assertRaises(ValueError):
                self.store.handle(dict(op="import", path=str(path)))
        self.assertEqual(read(self.store.path), self.data)

    def test_interrupted_replace(self):
        with patch("storage.os.replace", side_effect=OSError):
            with self.assertRaises(OSError):
                self.store.handle(dict(op="save", data=dict(version=1, notes=[], tasks=[])))
        self.assertEqual(read(self.store.path), self.data)
        self.assertEqual(self.store.data, self.data)


if __name__ == "__main__":
    unittest.main()
