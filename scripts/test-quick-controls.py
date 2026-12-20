import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "modules/frame"))
import quick_controls as controls


class QuickControlsTest(unittest.TestCase):
    @patch.object(controls, "get_sinks", return_value=([{"name": "a"}, {"name": "b"}], "a"))
    @patch.object(controls, "run_cmd", return_value=(0, ""))
    def test_select_connected_output(self, run, sinks):
        self.assertFalse(controls.select_sink("disconnected"))
        run.assert_not_called()
        self.assertEqual(controls.select_sink("b"), "b")
        run.assert_called_once_with(["pactl", "set-default-sink", "b"])

    @patch.object(controls.shutil, "which", return_value=True)
    @patch.object(controls, "run_cmd")
    def test_toggle_night_setting(self, run, which):
        for old, new in [("false", "true"), ("true", "false")]:
            run.side_effect = [(0, ""), (0, old), (0, ""), (0, "")]
            self.assertTrue(controls.toggle_night_light())
            self.assertEqual(run.call_args_list[-2].args[0][-1], new)

    @patch.object(controls, "get_night_light", return_value=False)
    @patch.object(controls, "run_cmd", return_value=(1, ""))
    def test_failed_write_skips_reload(self, run, current):
        self.assertFalse(controls.toggle_night_light())
        self.assertEqual(run.call_count, 1)


if __name__ == "__main__":
    unittest.main()
