from __future__ import annotations

import copy
import pathlib
import unittest
from unittest.mock import patch

from scripts.generate_site_data import (
    Problem,
    build_leaderboard_payload,
    build_problem_payload,
)
from scripts.results_schema import result_id


SHA = "a" * 40
REF = "b" * 40


def problem(
    problem_id: str = "two_plus_two",
    *,
    visible: bool = True,
) -> Problem:
    return Problem(
        id=problem_id,
        title=problem_id.replace("_", " ").title(),
        group="formalization-evaluation",
        status="active",
        visible=visible,
        statement_revision=1,
        tags=(),
        submitter="benchmark-author",
        module="LeanEval.TwoPlusTwo",
        notes=None,
        source=None,
        informal_solution=None,
        holes=(),
        challenge_path="generated/two_plus_two",
        sort_index=0,
    )


def schema_version_1_document() -> dict:
    return {
        "schema_version": 1,
        "user": "alice",
        "solved": {
            "Claude Opus 4.6": {
                "two_plus_two": {
                    "solved_at": "2026-04-11T10:45:00Z",
                    "benchmark_commit": SHA,
                    "submission_kind": "github_repo",
                    "submission_repo": "alice/proofs",
                    "submission_ref": REF,
                    "submission_public": True,
                    "issue_number": 42,
                    "production_description": "Agent harness.",
                    "legacy_extension_ignored_by_existing_reader": True,
                }
            }
        },
    }


def schema_version_2_record(
    revision: int = 1,
    accepted_at: str = "2026-04-11T10:45:00Z",
) -> dict:
    model = "Claude Opus 4.6"
    problem_id = "two_plus_two"
    return {
        "result_id": result_id("alice", model, problem_id, revision),
        "problem_id": problem_id,
        "statement_revision": revision,
        "declared_model": model,
        "accepted_at": accepted_at,
        "benchmark_commit": SHA,
        "intake": {"kind": "issue", "issue_number": 42},
        "submission": {
            "kind": "github_repo",
            "repo": "alice/proofs",
            "ref": REF,
            "public": True,
        },
        "production_metadata": {"production_description": "Agent harness."},
    }


def schema_version_2_document() -> dict:
    return {
        "schema_version": 2,
        "user": "alice",
        "results": [schema_version_2_record()],
    }


def build(raw: list[dict]) -> dict:
    with (
        patch("scripts.generate_site_data.git_head", return_value="c" * 40),
        patch("scripts.generate_site_data.utc_now", return_value="2026-08-20T00:00:00Z"),
    ):
        return build_leaderboard_payload(
            results_repo=pathlib.Path("results"),
            benchmark_repo=pathlib.Path("benchmark"),
            problems=[problem()],
            raw_results=raw,
        )


class ResultsCompatibilityTests(unittest.TestCase):
    def test_schema_versions_have_matching_visible_payloads(self) -> None:
        schema_version_1 = build([schema_version_1_document()])
        schema_version_2 = build([schema_version_2_document()])
        self.assertEqual(schema_version_1["raw_results_schema_versions"], [1])
        self.assertEqual(schema_version_2["raw_results_schema_versions"], [2])
        for payload in (schema_version_1, schema_version_2):
            entry = payload["entries"][0]
            self.assertEqual(entry["model_name"], "Claude Opus 4.6")
            self.assertEqual(entry["score"]["solved_main"], 1)
            self.assertEqual(entry["submitters"], [{"user": "alice", "solved_total": 1}])
            solved = entry["solved_problems"][0]
            self.assertEqual(solved["problem_id"], "two_plus_two")
            self.assertEqual(solved["production_description"], "Agent harness.")
            self.assertEqual(
                solved["public_solution"],
                {
                    "available": False,
                    "kind": None,
                    "repo": None,
                    "ref": None,
                    "url": None,
                },
            )

    def test_revision_records_do_not_double_count_current_problem_view(self) -> None:
        document = schema_version_2_document()
        later = copy.deepcopy(schema_version_2_record(2, "2026-05-01T00:00:00Z"))
        later["intake"]["issue_number"] = 43
        document["results"].append(later)
        payload = build([document])
        entry = payload["entries"][0]
        self.assertEqual(entry["score"]["solved_total"], 1)
        self.assertEqual(entry["submitters"][0]["solved_total"], 1)
        self.assertEqual(
            entry["solved_problems"][0]["solved_at"], "2026-04-11T10:45:00Z"
        )

    def test_retracted_results_are_not_public_or_scored(self) -> None:
        retracted = schema_version_2_document()
        retracted["user"] = "bob"
        retracted_record = retracted["results"][0]
        retracted_record["declared_model"] = "Ported Model"
        retracted_record["result_id"] = result_id(
            "bob", "Ported Model", "two_plus_two", 1
        )
        with (
            patch("scripts.generate_site_data.git_head", return_value="c" * 40),
            patch(
                "scripts.generate_site_data.utc_now",
                return_value="2026-08-20T00:00:00Z",
            ),
        ):
            unfiltered = build_leaderboard_payload(
                results_repo=pathlib.Path("results"),
                benchmark_repo=pathlib.Path("benchmark"),
                problems=[problem()],
                raw_results=[schema_version_2_document(), retracted],
            )
            leaderboard = build_leaderboard_payload(
                results_repo=pathlib.Path("results"),
                benchmark_repo=pathlib.Path("benchmark"),
                problems=[problem()],
                raw_results=[schema_version_2_document(), retracted],
                retracted_result_ids=frozenset({retracted_record["result_id"]}),
            )
        self.assertEqual(len(unfiltered["entries"]), 2)
        self.assertEqual(unfiltered["summary"]["submitters"], 2)
        self.assertEqual(
            [entry["model_name"] for entry in leaderboard["entries"]],
            ["Claude Opus 4.6"],
        )
        self.assertEqual(leaderboard["summary"]["submitters"], 1)
        self.assertEqual(
            leaderboard["entries"][0]["submitters"],
            [{"user": "alice", "solved_total": 1}],
        )
        self.assertNotIn(retracted_record["result_id"], str(leaderboard))

    def test_retracted_schema_version_1_results_match_by_derived_id(self) -> None:
        retracted = schema_version_1_document()
        retracted["user"] = "Bob"
        with (
            patch("scripts.generate_site_data.git_head", return_value="c" * 40),
            patch(
                "scripts.generate_site_data.utc_now",
                return_value="2026-08-20T00:00:00Z",
            ),
        ):
            leaderboard = build_leaderboard_payload(
                results_repo=pathlib.Path("results"),
                benchmark_repo=pathlib.Path("benchmark"),
                problems=[problem()],
                raw_results=[schema_version_2_document(), retracted],
                retracted_result_ids=frozenset(
                    {result_id("bob", "Claude Opus 4.6", "two_plus_two", 1)}
                ),
            )
        self.assertEqual(
            leaderboard["entries"][0]["submitters"],
            [{"user": "alice", "solved_total": 1}],
        )
        self.assertEqual(leaderboard["summary"]["submitters"], 1)

    def test_invalid_schema_version_2_fails_before_aggregation(self) -> None:
        document = schema_version_2_document()
        document["results"][0]["benchmark_commit"] = "mutable-main"
        with self.assertRaisesRegex(SystemExit, "benchmark_commit must be a SHA"):
            build([document])

    def test_hidden_catalog_problems_are_not_public_or_scored(self) -> None:
        visible = problem()
        hidden = problem("internal_fixture", visible=False)
        hidden_only = schema_version_1_document()
        hidden_only["user"] = "bob"
        hidden_only["solved"] = {
            "Hidden-only Model": {
                "internal_fixture": copy.deepcopy(
                    schema_version_1_document()["solved"]["Claude Opus 4.6"]["two_plus_two"]
                )
            }
        }

        with (
            patch("scripts.generate_site_data.git_head", return_value="c" * 40),
            patch(
                "scripts.generate_site_data.utc_now",
                return_value="2026-08-20T00:00:00Z",
            ),
        ):
            leaderboard = build_leaderboard_payload(
                results_repo=pathlib.Path("results"),
                benchmark_repo=pathlib.Path("benchmark"),
                problems=[visible, hidden],
                raw_results=[schema_version_1_document(), hidden_only],
            )
            problem_payload = build_problem_payload(
                pathlib.Path("benchmark"), [visible, hidden]
            )

        self.assertEqual(
            [item["id"] for item in problem_payload["problems"]], ["two_plus_two"]
        )
        public_problem = problem_payload["problems"][0]
        self.assertEqual(public_problem["group"], "formalization-evaluation")
        self.assertEqual(public_problem["status"], "active")
        self.assertEqual(public_problem["statement_revision"], 1)
        self.assertEqual(public_problem["tags"], [])
        self.assertTrue(public_problem["visible"])

        self.assertEqual(leaderboard["summary"]["problems"], 1)
        self.assertEqual(leaderboard["summary"]["submitters"], 1)
        self.assertEqual(len(leaderboard["entries"]), 1)
        self.assertEqual(leaderboard["entries"][0]["score"]["solved_total"], 1)
        self.assertEqual(
            leaderboard["entries"][0]["solved_problem_ids"], ["two_plus_two"]
        )


if __name__ == "__main__":
    unittest.main()
