import json
import pathlib
import tempfile
import unittest
from unittest.mock import MagicMock, patch
from types import SimpleNamespace

from scripts.generate_site_data import (
    benchmark_snapshot_lakefile,
    import_root,
    fetch_json_url,
    hoist_root_namespaces,
    isolate_fragment_scope,
    load_manifest,
    validate_generated_revisions,
    load_results,
    preserve_root_declarations,
    qualify_probability_root_opens,
)


class SnapshotContextTests(unittest.TestCase):
    @patch("scripts.generate_site_data.time.sleep")
    @patch("scripts.generate_site_data.urllib.request.urlopen")
    def test_retries_transient_json_fetches(
        self, urlopen: MagicMock, sleep: MagicMock
    ) -> None:
        response = MagicMock()
        response.__enter__.return_value.read.return_value = b'{"ok": true}'
        urlopen.side_effect = [OSError("rate limited"), response]

        self.assertEqual(
            fetch_json_url("https://example.test/data.json", retry_delay_seconds=2),
            {"ok": True},
        )
        self.assertEqual(urlopen.call_count, 2)
        sleep.assert_called_once_with(2)


class GeneratedRevisionTests(unittest.TestCase):
    def validate(self, rows, revision=2):
        with tempfile.TemporaryDirectory() as directory:
            root = pathlib.Path(directory)
            (root / "generated").mkdir()
            (root / "generated/index.json").write_text(json.dumps(rows))
            validate_generated_revisions(root, [SimpleNamespace(id="alpha", statement_revision=revision)])

    def test_matching_generated_revision_is_publishable(self):
        self.validate([{"id": "alpha", "statement_revision": 2}])

    def test_new_manifest_with_old_generated_statement_cannot_publish(self):
        with self.assertRaisesRegex(SystemExit, "alpha .*manifest 2, generated 1"):
            self.validate([{"id": "alpha", "statement_revision": 1}])

    def test_missing_generated_problem_cannot_publish(self):
        with self.assertRaisesRegex(SystemExit, "generated missing"):
            self.validate([])

    def test_malformed_or_duplicate_generated_revisions_cannot_publish(self):
        for rows in [None, [{"id": "alpha", "statement_revision": True}],
                     [{"id": "alpha", "statement_revision": 2}] * 2]:
            with self.subTest(rows=rows), self.assertRaises(SystemExit):
                self.validate(rows)


class CatalogMetadataTests(unittest.TestCase):
    manifest = """\
id = "alpha"
title = "Alpha"
group = "formalization-evaluation"
status = "draft"
visible = false
statement_revision = 2
tags = ["annals"]
module = "LeanEval.Alpha"
holes = ["alpha"]
submitter = "Alice"
"""

    @patch("scripts.generate_site_data.load_holes", return_value=())
    def test_loads_required_catalog_metadata(self, _load_holes: MagicMock) -> None:
        with tempfile.TemporaryDirectory() as directory:
            manifest_dir = pathlib.Path(directory)
            (manifest_dir / "alpha.toml").write_text(self.manifest)
            loaded = load_manifest(manifest_dir, pathlib.Path("benchmark"))

        self.assertEqual(len(loaded), 1)
        self.assertEqual(loaded[0].group, "formalization-evaluation")
        self.assertEqual(loaded[0].status, "draft")
        self.assertFalse(loaded[0].visible)
        self.assertEqual(loaded[0].statement_revision, 2)
        self.assertEqual(loaded[0].tags, ("annals",))

    @patch("scripts.generate_site_data.load_holes", return_value=())
    def test_missing_visible_field_fails_closed(self, _load_holes: MagicMock) -> None:
        with tempfile.TemporaryDirectory() as directory:
            manifest_dir = pathlib.Path(directory)
            (manifest_dir / "alpha.toml").write_text(
                self.manifest.replace("visible = false\n", "")
            )
            with self.assertRaisesRegex(SystemExit, "visible must be a boolean"):
                load_manifest(manifest_dir, pathlib.Path("benchmark"))


class ResultOwnerBindingTests(unittest.TestCase):
    def test_results_owner_must_match_canonical_filename(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = pathlib.Path(directory)
            (root / "bob.json").write_text(
                json.dumps({"schema_version": 1, "user": "alice", "solved": {}}),
                encoding="utf-8",
            )

            with self.assertRaisesRegex(SystemExit, "matching its filename"):
                load_results(root)

    def test_results_owner_filename_match_is_case_insensitive(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = pathlib.Path(directory)
            document = {"schema_version": 1, "user": "Alice", "solved": {}}
            (root / "alice.json").write_text(
                json.dumps(document), encoding="utf-8"
            )

            self.assertEqual(load_results(root), [document])


class SnapshotLakefileTests(unittest.TestCase):
    LAKEFILE = """
[[require]]
name = "TauCeti"
git = "https://github.com/TauCetiProject/TauCeti"
rev = "9965de63baed364af97a4148480b71072a4d21e3"

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4.git"
rev = "d13f23b723b8a846827a245b89c10fc7d3f11612"

[[require]]
name = "Cli"
git = "https://github.com/leanprover/lean4-cli"
"""

    def render(self, import_roots: set[str]) -> str:
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "lakefile.toml").write_text(self.LAKEFILE, encoding="utf-8")
            with patch(
                "scripts.generate_site_data.consumer_subverso_rev", return_value="abc123"
            ):
                return benchmark_snapshot_lakefile(root, import_roots)

    def test_imported_require_precedes_mathlib(self) -> None:
        text = self.render({"Mathlib", "TauCeti"})
        self.assertIn(
            '[[require]]\nname = "TauCeti"\n'
            'git = "https://github.com/TauCetiProject/TauCeti"\n'
            'rev = "9965de63baed364af97a4148480b71072a4d21e3"\n\n'
            '[[require]]\nname = "mathlib"\n',
            text,
        )
        self.assertNotIn("Cli", text)

    def test_import_root_ignores_comments_and_modifiers(self) -> None:
        self.assertEqual(import_root("import TauCeti.Foo -- why"), "TauCeti")
        self.assertEqual(import_root("public import TauCeti.Foo.Bar"), "TauCeti")
        self.assertEqual(import_root("import Mathlib"), "Mathlib")
        self.assertEqual(import_root("import all TauCeti.Foo--x"), "TauCeti")

    def test_mathlib_only_snapshot_is_unchanged(self) -> None:
        text = self.render({"Mathlib"})
        self.assertNotIn("TauCeti", text)
        self.assertTrue(
            text.startswith(
                'name = "benchmark-snapshot"\ndefaultTargets = ["BenchmarkProblems"]\n\n'
                '[[require]]\nname = "mathlib"\n'
            )
        )


class SnapshotTransformationTests(unittest.TestCase):
    def test_isolates_each_inlined_module_in_its_own_section(self) -> None:
        fragment = (
            "/-! A module doc. -/\n"
            "local notation \"∞\" => (0 : Nat)\n"
            "noncomputable section\n"
            "/-- A doc comment whose line starts with a keyword:\n"
            "section of a bundle. -/\n"
            "namespace Foo\n"
            "section Bar -- named\n"
            "end Bar\n"
            "end Foo"
        )

        self.assertEqual(
            isolate_fragment_scope(fragment),
            "section\n\n" + fragment + "\n\nend\n\nend",
        )

    def test_isolation_closes_scopes_innermost_first(self) -> None:
        self.assertEqual(
            isolate_fragment_scope("namespace A.B\nsection C\ndef x := 1"),
            "section\n\nnamespace A.B\nsection C\ndef x := 1\n\nend C\nend A.B\n\nend",
        )

    def test_isolation_leaves_balanced_fragments_closed(self) -> None:
        self.assertEqual(
            isolate_fragment_scope("namespace Foo\nuniverse u\nend Foo"),
            "section\n\nnamespace Foo\nuniverse u\nend Foo\n\nend",
        )

    def test_hoists_only_selected_top_level_namespaces(self) -> None:
        fragment = (
            "/-! doc -/\n"
            "namespace SimpleGraph\n"
            "section\n"
            "end\n"
            "def Space := Nat\n"
            "end SimpleGraph\n"
            "namespace Local\n"
            "namespace SimpleGraph\n"
            "end SimpleGraph\n"
            "end Local"
        )

        self.assertEqual(
            hoist_root_namespaces(fragment, {"SimpleGraph"}),
            (
                "namespace SimpleGraph\nsection\nend\ndef Space := Nat\nend SimpleGraph",
                "/-! doc -/\nnamespace Local\nnamespace SimpleGraph\nend SimpleGraph\nend Local",
            ),
        )

    def test_hoisting_rejects_unclosed_namespace(self) -> None:
        with self.assertRaises(ValueError):
            hoist_root_namespaces("namespace SimpleGraph\ndef x := 1", {"SimpleGraph"})

    def test_roots_only_explicitly_selected_dotted_declarations(self) -> None:
        fragment = (
            "def Nat.IsCubeFree (n : Nat) : Prop := True\n"
            "noncomputable def Local.helper : Nat := 1\n"
            "def _root_.Nat.AlreadyRooted : Nat := 2"
        )

        self.assertEqual(
            preserve_root_declarations(fragment, {"Nat.IsCubeFree"}),
            (
                "def _root_.Nat.IsCubeFree (n : Nat) : Prop := True\n"
                "noncomputable def Local.helper : Nat := 1\n"
                "def _root_.Nat.AlreadyRooted : Nat := 2"
            ),
        )

    def test_qualifies_only_ordinary_probability_opens(self) -> None:
        fragment = (
            "  open  ProbabilityTheory MeasureTheory -- needed for measures\n"
            "open scoped ProbabilityTheory\n"
            "namespace ProbabilityTheory"
        )

        self.assertEqual(
            qualify_probability_root_opens(fragment),
            (
                "  open  _root_.ProbabilityTheory MeasureTheory -- needed for measures\n"
                "open scoped ProbabilityTheory\n"
                "namespace ProbabilityTheory"
            ),
        )


if __name__ == "__main__":
    unittest.main()
