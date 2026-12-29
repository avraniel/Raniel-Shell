import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "modules/frame"))
from codex_approvals import Inbox, review


class ApprovalTest(unittest.TestCase):
    def setUp(self):
        self.box = Inbox()
        self.params = dict(threadId="a", command="pwd", cwd="/tmp")
        self.request = dict(method="item/commandExecution/requestApproval", id=17, params=self.params)
        self.box.waiting.add("a")
        self.box.event(self.request)
        self.token = self.box.pending["a", 17]["token"]

    def test_explicit_decision_only_once(self):
        for decision in ("acceptForSession", "", "cancel"):
            self.assertIsNone(self.box.decide(dict(token=self.token, decision=decision)))
        click = dict(token=self.token, decision="accept")
        self.assertEqual(self.box.decide(click), dict(id=17, result=dict(decision="accept")))
        self.box.event(self.request)
        self.assertIsNone(self.box.decide(click))

    def test_resolved_or_replaced(self):
        self.box.event(dict(method="serverRequest/resolved", params=dict(threadId="a", requestId=17)))
        self.box.event(self.request)
        self.assertIsNone(self.box.decide(dict(token=self.token, decision="accept")))
        new = self.box.pending["a", 17]["token"]
        self.assertEqual(self.box.decide(dict(token=new, decision="decline"))["result"]["decision"], "decline")

    def test_live_cli_accept_cancel_choices(self):
        for decision in ("accept", "cancel"):
            self.box.clear("a")
            self.box.waiting.add("a")
            self.params["availableDecisions"] = ["accept", {"acceptWithExecpolicyAmendment": {}}, "cancel"]
            self.box.event(self.request)
            card = self.box.pending["a", 17]
            self.assertEqual(card["negative"], "cancel")
            self.assertIsNone(self.box.decide(dict(token=card["token"], decision="decline")))
            reply = self.box.decide(dict(token=card["token"], decision=decision))
            self.assertEqual(reply["result"]["decision"], decision)

    def test_unsupported(self):
        for extra in [dict(command=""), dict(command="pwd\u202e"), dict(kind="writeStdin"),
                      dict(additionalPermissions={"network": True}), dict(availableDecisions=["cancel"])]:
            self.assertIsNone(review(self.params | extra))

    def test_other_client_or_thread_finished(self):
        self.box.clear("a")
        self.assertIsNone(self.box.decide(dict(token=self.token, decision="accept")))


if __name__ == "__main__":
    unittest.main()
