import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SOURCE_SCRIPT = (
    Path(__file__).resolve().parents[1]
    / "hooks"
    / "tools"
    / "superpowers_activation.py"
)
MARKER = "[SuperpowersActivation]"


class SuperpowersActivationTest(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.root = Path(self.temp_dir.name)
        self.script = self.root / "hooks" / "tools" / "superpowers_activation.py"
        self.script.parent.mkdir(parents=True)
        shutil.copy2(SOURCE_SCRIPT, self.script)

        skill = self.root / "skills" / "using-superpowers-vibe" / "SKILL.md"
        skill.parent.mkdir(parents=True)
        skill.write_text("skill de test\n", encoding="utf-8")

    def tearDown(self):
        self.temp_dir.cleanup()

    def run_payload(self, payload):
        stdin = payload if isinstance(payload, str) else json.dumps(payload)
        result = subprocess.run(
            [sys.executable, str(self.script)],
            input=stdin,
            text=True,
            capture_output=True,
            timeout=10,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, "")
        return result.stdout

    def run_hook(self, session_id, turn_id):
        return self.run_payload(
            {
                "hook_event_name": "pre_agent",
                "session_id": session_id,
                "turn_id": turn_id,
                "prompt": "message de test",
            }
        )

    def assert_injection(self, output):
        context = json.loads(output)["hook_specific_output"]["additional_context"]
        self.assertIn(MARKER, context)
        self.assertIn("skill de test", context)

    def state_path(self, session_id):
        return self.root / "hooks" / ".state" / f"superpowers_{session_id}.json"

    def write_state(self, session_id, injected_turns):
        state = self.state_path(session_id)
        state.parent.mkdir(parents=True, exist_ok=True)
        state.write_text(
            json.dumps({"injected_turns": injected_turns}), encoding="utf-8"
        )

    def test_first_turn_injects_the_skill(self):
        output = self.run_hook("session-first", "turn-1")

        self.assert_injection(output)

    def test_next_turn_does_not_inject_the_skill_again(self):
        self.run_hook("session-repeat", "turn-1")

        second_output = self.run_hook("session-repeat", "turn-2")

        self.assertEqual(second_output, "")

    def test_existing_state_does_not_inject_after_the_fix(self):
        self.write_state("session-existing", ["turn-old"])

        output = self.run_hook("session-existing", "turn-new")

        self.assertEqual(output, "")

    def test_new_session_receives_the_skill(self):
        first_output = self.run_hook("session-a", "turn-1")
        second_output = self.run_hook("session-b", "turn-1")

        self.assert_injection(first_output)
        self.assert_injection(second_output)

    def test_same_turn_is_not_injected_twice(self):
        self.run_hook("session-same-turn", "turn-1")

        second_output = self.run_hook("session-same-turn", "turn-1")

        self.assertEqual(second_output, "")

    def test_invalid_json_exits_zero_without_output(self):
        self.assertEqual(self.run_payload("{invalid json"), "")

    def test_wrong_event_exits_zero_without_output(self):
        output = self.run_payload(
            {
                "hook_event_name": "session_start",
                "session_id": "session-event",
                "turn_id": "turn-1",
            }
        )

        self.assertEqual(output, "")

    def test_missing_skill_exits_zero_without_writing_state(self):
        skill = self.root / "skills" / "using-superpowers-vibe" / "SKILL.md"
        skill.unlink()

        output = self.run_hook("session-missing-skill", "turn-1")

        self.assertEqual(output, "")
        self.assertFalse(self.state_path("session-missing-skill").exists())

    def test_corrupt_state_recovers_with_a_valid_injection(self):
        state = self.state_path("session-corrupt")
        state.parent.mkdir(parents=True)
        state.write_text("{not json", encoding="utf-8")

        output = self.run_hook("session-corrupt", "turn-1")

        self.assert_injection(output)
        self.assertEqual(
            json.loads(state.read_text(encoding="utf-8"))["injected_turns"],
            ["turn-1"],
        )

    def test_non_dict_state_exits_zero_without_output(self):
        state = self.state_path("session-list-state")
        state.parent.mkdir(parents=True)
        state.write_text("[]", encoding="utf-8")

        output = self.run_hook("session-list-state", "turn-1")

        self.assertEqual(output, "")

    def test_state_write_failure_does_not_block_the_hook(self):
        state_dir = self.root / "hooks" / ".state"
        state_dir.write_text("not a directory", encoding="utf-8")

        output = self.run_hook("session-unwritable-state", "turn-1")

        self.assert_injection(output)


if __name__ == "__main__":
    unittest.main()
