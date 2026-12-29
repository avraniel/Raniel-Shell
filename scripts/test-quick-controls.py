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
        run.side_effect = [(0, ""), (0, "b")]
        self.assertEqual(controls.select_sink("b"), "b")
        self.assertEqual(run.call_args_list[0].args[0], ["pactl", "set-default-sink", "b"])
        run.side_effect = [(0, ""), (0, "a")]
        self.assertFalse(controls.select_sink("b"))

    @patch.object(controls.shutil, "which", return_value=True)
    @patch.object(controls, "run_cmd")
    def test_hotplug_and_missing_devices(self, run, which):
        devices = '[{}, null, {"name":"a"}, {"name":"a"}, {"name":"usb-Topping_DX1"}]'
        for data, expected in [(devices, ["a", "usb-Topping_DX1"]),
                               ('[{"name":"a"}]', ["a"]), ("[]", []), ("bad", [])]:
            run.side_effect = [(0, "a"), (0, data)]
            self.assertEqual([s["name"] for s in controls.get_sinks()[0]], expected)
        run.side_effect = [(1, ""), (1, "")]
        self.assertFalse(controls.select_sink("gone"))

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
