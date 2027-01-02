"""The suite for the item store: send, answer-item, items, and the two blocks status shows.

A session writes only in the project it works in, so work it finds for another project on this machine is sent as an
item: one record in a store under the state home. The receiving project's status shows it until it is answered there,
accepted into a plan item or declined with a reason; the sending project's status shows what still waits.

Each case stands beside a control on the same fixture that must behave differently:
  a  send writes one record with every field and prints its id, and touches neither project / the hash sees a planted write
  b  the receiver's status shows the block / a third project's shows neither
  c  the sender's status shows the block / once every item is answered neither does
  d  accepted into an unfinished workstream, an unfinished phase, a delivered phase / an unanswered item is SENT
  e  declined with a reason / an accepted item has none
  f  every refusal, by its code, its message and nothing written / a success of each verb on the same store
  g  the listing both ways, one item in full, an unknown id / a project with none prints the none line
  h  a receiver that shares its progress, and one with no phases yet / a folder with no state is refused
  i  with the store's lock held, send exits 89 and writes nothing / after the release it sends; 20 rounds of two writers
     give 40 ids
  j  every child finds the fake gh, and none calls it

Every refusal row asks for the message as well as the code, and a row that says something is not printed also asks for
exit 0 and a line its fixture prints.
"""
import os
import re
import shutil

from harness import (HeldLock, Suite, file_hash, has, listed, main, overlapped, read_json, rows, run, state_folder, together,
                     tree_hash, write)

ROUNDS = 20
FIELDS = "id from fromPhase to title detail created keelVersion state answeredAt into reason".split()


def sent_id(text):
    found = re.search(r"Sent item (I\d{4})", text)
    return found.group(1) if found else "none"


@rows
class Items(Suite):
    ROWS = (
        "HARNESS-fake-gh-first-on-path", "HARNESS-state-in-scratch-home", "HARNESS-receiver-fixture-stages",
        "a-case-send-prints-id", "a-case-one-record-with-every-field", "a-case-both-projects-unchanged",
        "a-control-hash-sees-a-write", "b-case-receiver-status-block", "b-control-third-project-silent",
        "c-case-sender-status-block", "d-control-unanswered-item-is-sent", "d-case-accepted-into-unfinished-workstream",
        "d-case-accepted-into-unfinished-phase", "d-case-accepted-into-delivered-phase", "e-case-declined-records-reason",
        "e-control-accepted-has-no-reason", "c-control-answered-sender-silent", "c-control-answered-receiver-silent",
        "f-case-send-without-to-90", "f-case-send-without-title-90", "f-case-send-without-detail-90",
        "f-case-send-title-over-100-90", "f-case-send-title-line-break-90", "f-case-send-unknown-project-91",
        "f-case-send-to-itself-90", "f-case-send-unknown-phase-94", "f-case-quarantine-two-line-detail-97",
        "f-case-quarantine-detail-over-240-97", "f-control-quarantine-reference-sent",
        "f-control-send-succeeds-on-the-same-store", "f-case-answer-unknown-id-94", "f-case-answer-malformed-id-90",
        "f-case-answer-not-the-receiver-90", "f-case-answer-already-answered-90", "f-case-answer-as-neither-value-90",
        "f-case-answer-accepted-without-into-90", "f-case-answer-into-malformed-90", "f-case-answer-into-no-workstream-94",
        "f-case-answer-into-no-phase-94", "f-case-answer-into-abandoned-workstream-90",
        "f-case-answer-into-abandoned-phase-90", "f-case-answer-into-phase-under-abandoned-workstream-90",
        "f-case-answer-declined-without-detail-95", "f-case-answer-into-on-declined-90",
        "f-case-answer-detail-on-accepted-90", "f-control-answer-succeeds-on-the-same-store",
        "f-case-answer-unparseable-item-96", "f-case-items-unparseable-item-96",
        "f-control-listing-skips-an-unparseable-item", "g-case-receiver-listing", "g-case-sender-listing",
        "g-case-items-id-prints-the-detail", "g-case-items-unknown-id-94", "g-case-items-malformed-id-90",
        "g-control-third-project-none-line", "HARNESS-shared-fixture-exported", "h-case-send-to-a-shared-receiver",
        "h-case-shared-receiver-status-block", "h-control-folder-with-no-state-91",
        "f-case-answer-into-handed-over-phase-90", "h-control-accepted-into-the-successor",
        "h-control-no-phases-before-a-send-silent", "h-case-no-phases-receiver-status-block",
        "i-case-held-lock-89-nothing-written", "i-control-after-release-sent", "i-case-two-writers-distinct-ids",
        "HARNESS-fake-gh-never-called",
    )

    # ------------------------------------------------------------- the store --

    @classmethod
    def count(cls):
        return len([name for name in listed(cls.store) if re.match(r"^I\d{4}\.json$", name)])

    @classmethod
    def item(cls, item_id):
        path = os.path.join(cls.store, item_id + ".json")
        return read_json(path) if os.path.isfile(path) else {}

    @classmethod
    def send(cls, origin, to, title, detail, *more):
        return cls.world.keel("send", "-Path", origin, "-To", to, "-Title", title, "-Detail", detail, *more)

    @classmethod
    def answer(cls, root, item_id, word, *more):
        return cls.world.keel("answer-item", "-Path", root, "-Id", item_id, "-As", word, *more)

    @classmethod
    def status(cls, root):
        return cls.world.keel("status", "-Path", root)

    @classmethod
    def refused(cls, row, code, message, *args, watch=None):
        """A refusal: its code, its message, no new record, and the named item's bytes as they were."""
        count, path = cls.count(), os.path.join(cls.store, "%s.json" % watch)
        held = file_hash(path)
        done = cls.world.keel(*args)
        cls.record(row, done.code == code and message in done.text and cls.count() == count
                   and (watch is None or held != "" and held == file_hash(path)), done)

    # ---------------------------------------------------------- the fixtures --

    @classmethod
    def project(cls, letter, *flags, git=False):
        world = cls.world
        root = os.path.join(world.base, letter, "proj" + letter)
        os.makedirs(root)
        if git:
            world.repo(root)
        world.must("init-project", "-Path", root, "-Title", "items fixture " + letter.upper(), *(() if git else ("-NoGit",)), *flags)
        world.must("add-goal", "-Path", root, "-Id", "G1", "-Text", "fixture goal")
        cls.workstream(root, "W1")
        return root

    @classmethod
    def workstream(cls, root, ws):
        cls.world.must("add-workstream", "-Path", root, "-Id", ws, "-Title", "fixture " + ws, "-Parent", "root", "-Goals", "G1",
                       "-Express")

    @classmethod
    def phase(cls, root, phase):
        if not phase.startswith("W1."):
            cls.workstream(root, phase.split(".")[0])
        cls.world.must("add-phase", "-Path", root, "-Phase", phase, "-Scope", "fixture phase", "-Actor", "agent", "-RunOrder", "1")

    @classmethod
    def deliver(cls, root, slug, phase):
        """Takes a phase through all eight gates, each with the artifact its contract asks for."""
        folder = os.path.join(state_folder(cls.world.home, slug), "phases", phase)
        for gate, verdict, name, text in (
                ("ground", "DONE", "grounding.md", "Measured: a fixture\nNot read: nothing else\n"),
                ("investigate", "DONE", "investigation.md", "Positive control: a fixture\n"),
                ("plan", "APPROVED", "plan.md", "# plan\n\n## Changes\n\n- one fixture change\n"),
                ("implement", "DONE", "act-log.md", "Done by: claude\nDone on: 2026-01-01\nProduced: nothing\n"),
                ("verify", "PASS", "verify-report.md",
                 "| %s-C1 | PASS | run-by: suite |\n\nPositive control: a fixture\n" % phase),
                ("human", "APPROVED", None, None), ("enact", "N/A", None, None),
                ("record", "DONE", "delivery-record.md",
                 "%s delivered.\n\nDocs impact: none\nRemaining phases: unchanged\n" % phase)):
            if name:
                write(os.path.join(folder, name), text)
            cls.world.must("record-verdict", "-Path", root, "-Phase", phase, "-Gate", gate, "-Verdict", verdict)

    @classmethod
    def scenario(cls):
        world, record = cls.world, cls.record
        cls.store = os.path.join(world.home, ".keel", "items")
        found = run(world.python("-c", "import sys; sys.path.insert(0, %r); from keel_state.proc import find; print(find('gh'))"
                                 % cls.wrappers()), world.env(), world.base)
        record("HARNESS-fake-gh-first-on-path", os.path.dirname(found.text.strip()) == world.fakes, found)

        cls.a, cls.b = cls.project("a"), cls.project("b")
        cls.q, cls.r, cls.t = cls.project("q", "-Quarantine"), cls.project("r"), cls.project("t")
        for root in (cls.a, cls.b, cls.q, cls.r, cls.t):
            cls.phase(root, "W1.1")
        cls.phase(cls.b, "W2.1")
        cls.deliver(cls.b, "projb", "W2.1")
        cls.phase(cls.b, "W3.1")
        cls.phase(cls.b, "W4.1")
        for what in (("-Phase", "W3.1"), ("-Ws", "W3"), ("-Phase", "W4.1")):  # a workstream only once its phases are
            world.must("abandon", "-Path", cls.b, *what, "-Detail", "fixture: never ran")

        done = cls.status(cls.a)
        record("HARNESS-state-in-scratch-home",
               done.code == 0 and os.path.isfile(os.path.join(state_folder(world.home, "proja"), "state.json")), done)
        stages = {one["id"]: one["stage"] for one in read_json(os.path.join(state_folder(world.home, "projb"), "state.json"))["phases"]}
        record("HARNESS-receiver-fixture-stages", [stages[name] for name in ("W2.1", "W3.1", "W4.1")]
               == ["delivered", "abandoned", "abandoned"], str(stages))
        cls.answers()
        cls.refusals()
        cls.listings()
        cls.receivers()
        cls.lock_and_writers()
        calls = world.gh_calls()
        record("HARNESS-fake-gh-never-called", not calls, "calls to gh: %d" % len(calls))

    @staticmethod
    def wrappers():
        from harness import WRAPPERS
        return WRAPPERS

    # ------------------------------------------------------------- the cases --

    @classmethod
    def answers(cls):
        world, record, a, b = cls.world, cls.record, cls.a, cls.b
        title = "Follow-up: point the monthly report at the ledger export"
        detail = "Replace the line 'reads totals from the old CSV' in the report spec\nwith 'reads totals from the ledger export'."
        folders = [a, b, state_folder(world.home, "proja"), state_folder(world.home, "projb")]
        before, count = [tree_hash(one) for one in folders], cls.count()
        done = cls.send(a, "projb", title, detail, "-Phase", "W1.1")
        cls.first = first = sent_id(done.text)
        record("a-case-send-prints-id", done.code == 0 and first != "none", done)
        held = cls.item(first)
        wanted = {"from": "proja", "fromPhase": "W1.1", "to": "projb", "title": title, "detail": detail, "state": "SENT",
                  "answeredAt": None, "into": None, "reason": None}
        record("a-case-one-record-with-every-field",
               cls.count() == count + 1 and list(held) == FIELDS and all(held[name] == value for name, value in wanted.items())
               and bool(held["created"]) and bool(held["keelVersion"]), str(list(held)))
        record("a-case-both-projects-unchanged", done.code == 0 and "" not in before and before == [tree_hash(one) for one in folders],
               done)
        copy = os.path.join(world.base, "copy", "projb")
        shutil.copytree(b, copy)
        same = tree_hash(copy) == before[1]
        write(os.path.join(copy, "plan", "spec.md"), "a planted write\n")
        record("a-control-hash-sees-a-write", same and tree_hash(copy) != before[1],
               "the copy hashed the same: %s; it differs after a planted write: %s" % (same, tree_hash(copy) != before[1]))

        done = cls.status(b)
        record("b-case-receiver-status-block", done.code == 0 and has(
            done.text, "1 item(s) received and not yet answered:", "%s from proja: %s" % (first, title), " items -Id <id>"), done)
        done = cls.status(cls.t)
        record("b-control-third-project-silent", done.code == 0 and "root:" in done.text
               and "item(s) received" not in done.text and "item(s) sent" not in done.text, done)
        done = cls.status(a)
        record("c-case-sender-status-block", done.code == 0 and has(
            done.text, "1 item(s) sent and not yet answered:", "%s to projb: %s" % (first, title)), done)

        second, third, cls.fourth = (sent_id(cls.send(a, "projb", name + " follow-up", "a piece of work").text)
                                     for name in ("second", "third", "fourth"))
        held = cls.item(first)
        record("d-control-unanswered-item-is-sent", held["state"] == "SENT" and held["into"] is None, str(held["state"]))
        for what, item_id, into in (("unfinished-workstream", first, "W1"), ("unfinished-phase", second, "W1.1"),
                                    ("delivered-phase", third, "W2.1")):
            done, held = cls.answer(b, item_id, "accepted", "-Into", into), cls.item(item_id)
            record("d-case-accepted-into-" + what, done.code == 0 and "ACCEPTED into " + into in done.text
                   and held["state"] == "ACCEPTED" and held["into"] == into and bool(held["answeredAt"]), done)

        cls.reason = "Already tracked in this project as a ticket of its own."
        done, held = cls.answer(b, cls.fourth, "declined", "-Detail", cls.reason), cls.item(cls.fourth)
        record("e-case-declined-records-reason", done.code == 0
               and (held["state"], held["reason"], held["into"]) == ("DECLINED", cls.reason, None), done)
        held = cls.item(first)
        record("e-control-accepted-has-no-reason", held["state"] == "ACCEPTED" and held["reason"] is None, str(held["state"]))
        for side, root, block in (("sender", a, "item(s) sent"), ("receiver", b, "item(s) received")):
            done = cls.status(root)
            record("c-control-answered-%s-silent" % side, done.code == 0 and "root:" in done.text and block not in done.text, done)

    @classmethod
    def refusals(cls):
        world, record, a, b, q = cls.world, cls.record, cls.a, cls.b, cls.q
        to, title, detail = ("-To", "projb"), ("-Title", "t"), ("-Detail", "d")
        one_line = "-Title must be one line of 1 to 100 characters"
        for row, code, message, words in (
                ("without-to-90", 90, "-To is required for 'send'", title + detail),
                ("without-title-90", 90, "-Title is required for 'send'", to + detail),
                ("without-detail-90", 90, "-Detail is required for 'send'", to + title),
                ("title-over-100-90", 90, one_line, to + ("-Title", "x" * 101) + detail),
                ("title-line-break-90", 90, one_line, to + ("-Title", "two\nlines") + detail),
                ("unknown-project-91", 91, "No project 'nosuch' is known on this machine", ("-To", "nosuch") + title + detail),
                ("to-itself-90", 90, "-To 'proja' is this project", ("-To", "proja") + title + detail),
                ("unknown-phase-94", 94, "Phase 'W9.9' is not declared", to + title + detail + ("-Phase", "W9.9"))):
            cls.refused("f-case-send-" + row, code, message, "send", "-Path", a, *words)
        for row, text in (("two-line-detail-97", "line one\nline two"), ("detail-over-240-97", "y" * 241)):
            cls.refused("f-case-quarantine-" + row, 97, "has quarantine on, so an item's detail must be a REFERENCE",
                        "send", "-Path", q, "-To", "projr", *title, "-Detail", text)
        count = cls.count()
        done = cls.send(q, "projr", "a quarantined follow-up", "notes/follow-up.md - the report follow-up, one line")
        record("f-control-quarantine-reference-sent", done.code == 0 and cls.count() == count + 1, done)
        done = cls.send(a, "projb", "fifth follow-up", "the item the answer refusals use")
        fifth = sent_id(done.text)
        record("f-control-send-succeeds-on-the-same-store", done.code == 0 and cls.count() == count + 2, done)

        because, accept = ("-Detail", "x"), ("-As", "accepted")
        decline = ("-As", "declined")
        for row, code, message, root, item_id, words in (
                ("unknown-id-94", 94, "Item 'I0999' does not exist on this machine", b, "I0999", decline + because),
                ("malformed-id-90", 90, "-Id 'x1' is not an item id", b, "x1", decline + because),
                ("not-the-receiver-90", 90, "was sent to 'projb', not to this project 'proja'", a, fifth, decline + because),
                ("already-answered-90", 90, "is already ACCEPTED into W1", b, cls.first, decline + because),
                ("as-neither-value-90", 90, "-As 'maybe' is not valid", b, fifth, ("-As", "maybe") + because),
                ("accepted-without-into-90", 90, "-Into is required to accept an item", b, fifth, accept),
                ("into-malformed-90", 90, "-Into 'E1' is not a workstream or phase id", b, fifth, accept + ("-Into", "E1")),
                ("into-no-workstream-94", 94, "-Into 'W9' names no workstream", b, fifth, accept + ("-Into", "W9")),
                ("into-no-phase-94", 94, "-Into 'W9.9' names no phase", b, fifth, accept + ("-Into", "W9.9")),
                ("into-abandoned-workstream-90", 90, "-Into 'W3' is ABANDONED", b, fifth, accept + ("-Into", "W3")),
                ("into-abandoned-phase-90", 90, "-Into 'W4.1' is abandoned", b, fifth, accept + ("-Into", "W4.1")),
                ("into-phase-under-abandoned-workstream-90", 90, "under the ABANDONED workstream W3", b, fifth,
                 accept + ("-Into", "W3.1")),
                ("declined-without-detail-95", 95, "-Detail is required to decline an item", b, fifth, decline),
                ("into-on-declined-90", 90, "a declined item lands nowhere", b, fifth, decline + because + ("-Into", "W1")),
                ("detail-on-accepted-90", 90, "-Detail is the reason an item is declined", b, fifth,
                 accept + ("-Into", "W1") + because)):
            cls.refused("f-case-answer-" + row, code, message, "answer-item", "-Path", root, "-Id", item_id, *words,
                        watch=item_id if item_id in (fifth, cls.first) else None)
        done = cls.answer(b, fifth, "accepted", "-Into", "W1.1")
        record("f-control-answer-succeeds-on-the-same-store", done.code == 0 and cls.item(fifth)["state"] == "ACCEPTED", done)

        # A record that is not JSON, in a home of its own so that it never meets this store's ids.
        home = world.folder("home2")
        path = os.path.join(home, ".keel", "items", "I0001.json")
        write(path, "{ not json")
        held = file_hash(path)
        done = world.keel("answer-item", "-Path", b, "-Id", "I0001", *decline, *because, home=home)
        broken = "Item 'I0001' did not parse to an object"
        record("f-case-answer-unparseable-item-96", done.code == 96 and broken in done.text and file_hash(path) == held, done)
        done = world.keel("items", "-Path", b, "-Id", "I0001", home=home)
        record("f-case-items-unparseable-item-96", done.code == 96 and broken in done.text, done)
        done = world.keel("items", "-Path", b, home=home)
        record("f-control-listing-skips-an-unparseable-item",
               done.code == 0 and "No items sent from or to 'projb' on this machine." in done.text, done)

    @classmethod
    def listings(cls):
        keel, record, a, b, first = cls.world.keel, cls.record, cls.a, cls.b, cls.first
        done = keel("items", "-Path", b)
        record("g-case-receiver-listing", done.code == 0
               and has(done.text, first + "  from proja", "ACCEPTED", "DECLINED", "into W2.1"), done)
        done = keel("items", "-Path", a)
        record("g-case-sender-listing", done.code == 0
               and has(done.text, cls.fourth + "  to projb", "reason: " + cls.reason, "into W1"), done)
        done = keel("items", "-Path", a, "-Id", first)
        record("g-case-items-id-prints-the-detail", done.code == 0 and has(
            done.text, "Replace the line 'reads totals from the old CSV' in the report spec",
            "with 'reads totals from the ledger export'.", "accepted into W1"), done)
        done = keel("items", "-Path", a, "-Id", "I0999")
        record("g-case-items-unknown-id-94", done.code == 94 and "Item 'I0999' does not exist on this machine" in done.text, done)
        done = keel("items", "-Path", a, "-Id", "x1")
        record("g-case-items-malformed-id-90", done.code == 90 and "-Id 'x1' is not an item id" in done.text, done)
        done = keel("items", "-Path", cls.t)
        record("g-control-third-project-none-line", done.code == 0
               and "No items sent from or to 'projt' on this machine." in done.text and not re.search(r"I\d{4}", done.text), done)

    @classmethod
    def receivers(cls):
        """A receiver that shares its progress and has handed a phase over, a folder with no state, and one with no phases."""
        world, record, r = cls.world, cls.record, cls.r
        s = cls.project("s", git=True)
        world.commit(s)
        world.must("share-progress", "-Path", s)
        cls.phase(s, "W1.1")
        world.must("set-stage", "-Path", s, "-Phase", "W1.1", "-Stage", "grounding")
        (person,) = listed(os.path.join(s, "progress", "people"))
        world.must("hand-over", "-Path", s, "-Phase", "W1.1", "-To", person[:-len(".json")], "-Detail", "fixture: handed over")
        names = os.listdir(state_folder(world.home, "projs"))
        record("HARNESS-shared-fixture-exported",
               any(name.startswith("state.json.shared-") for name in names) and "state.json" not in names, str(names))
        done = cls.send(r, "projs", "work for the shared project", "a follow-up for S")
        sent = sent_id(done.text)
        record("h-case-send-to-a-shared-receiver", done.code == 0 and cls.item(sent).get("to") == "projs", done)
        done = cls.status(s)
        record("h-case-shared-receiver-status-block", done.code == 0 and has(
            done.text, "1 item(s) received and not yet answered:", sent + " from projr: work for the shared project"), done)
        os.makedirs(os.path.join(state_folder(world.home, "ghost"), "phases"))
        cls.refused("h-control-folder-with-no-state-91", 91, "No project 'ghost' is known on this machine",
                    "send", "-Path", r, "-To", "ghost", "-Title", "t", "-Detail", "d")
        cls.refused("f-case-answer-into-handed-over-phase-90", 90,
                    "-Into 'W1.1' was handed over and is finished: W1.1b continues it",
                    "answer-item", "-Path", s, "-Id", sent, "-As", "accepted", "-Into", "W1.1", watch=sent)
        done = cls.answer(s, sent, "accepted", "-Into", "W1.1b")
        record("h-control-accepted-into-the-successor", done.code == 0 and cls.item(sent)["into"] == "W1.1b", done)

        n = os.path.join(world.base, "n", "projn")
        os.makedirs(n)
        world.must("init-project", "-Path", n, "-Title", "items fixture N", "-NoGit")
        done = cls.status(n)
        record("h-control-no-phases-before-a-send-silent", done.code == 0 and "No phases declared yet." in done.text
               and "item(s) received" not in done.text, done)
        sent = sent_id(cls.send(r, "projn", "work for a new project", "a follow-up for N").text)
        done = cls.status(n)
        record("h-case-no-phases-receiver-status-block", done.code == 0 and has(
            done.text, "No phases declared yet.", sent + " from projr: work for a new project"), done)

    @classmethod
    def lock_and_writers(cls):
        world, record, q = cls.world, cls.record, cls.q
        count = cls.count()
        with HeldLock(world.home, cls.store):
            done = cls.send(q, "projr", "held", "sent while the lock is held")
        record("i-case-held-lock-89-nothing-written",
               done.code == 89 and "is writing the item store" in done.text and cls.count() == count, done)
        done = cls.send(q, "projr", "released", "sent once the lock is free")
        record("i-control-after-release-sent", done.code == 0 and cls.count() == count + 1, done)

        count = cls.count()
        pairs = together(lambda number, side: world.writer(
            "send", "-Path", q, "-To", "projr", "-Title", "concurrent %s %d" % (side, number), "-Detail", "a reference, round %d"
            % number), ROUNDS, more=0)
        sent = [writer for pair in pairs for writer in pair]
        ids = {sent_id(writer.text) for writer in sent} - {"none"}
        record("i-case-two-writers-distinct-ids",
               all(writer.code == 0 for writer in sent) and len(ids) == 2 * ROUNDS and cls.count() == count + 2 * ROUNDS,
               "%d rounds, %d overlapped; %d of %d ids distinct, %d records added"
               % (len(pairs), sum(overlapped(*pair) for pair in pairs), len(ids), 2 * ROUNDS, cls.count() - count))


if __name__ == "__main__":
    main()
