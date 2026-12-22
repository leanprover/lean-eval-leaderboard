import Lean.Data.Json
import VersoBlog

open Lean
open Lean.Elab Term
open Verso Doc Doc.Elab
open Verso.Genre.Blog
open Verso.Code.External

namespace LeaderboardSite.Data

structure BenchmarkInfo where
  repo : String
  commit : String
deriving FromJson

/-- One `@[eval_problem]`-annotated declaration. Multiple holes may belong
to the same `manifests/problems/<id>.toml` entry; they are rendered together
as a stack on the problems page and in home-page popovers. -/
structure Hole where
  /-- Fully-qualified declaration name (e.g. `LeanEval.Foo.bar`). -/
  name : String
  /-- Short basename (e.g. `bar`); unique within one problem. -/
  basename : String
  /-- Kernel-level kind: `theorem` / `def` / `instance` / `opaque`. The
  `body` text below already starts with the right Lean keyword, so the
  renderer keys off the body's leading token rather than this field. -/
  kind : String
  /-- Trimmed source body, with `@[eval_problem]` already stripped. -/
  body : String
deriving Inhabited, Quote, Repr

instance : FromJson Hole where
  fromJson? json := do
    return {
      name := ← json.getObjValAs? String "name"
      basename := ← json.getObjValAs? String "basename"
      kind := ← json.getObjValAs? String "kind"
      body := ← json.getObjValAs? String "body"
    }

structure ProblemEntry where
  id : String
  title : String
  group : String
  status : String
  visible : Bool
  statementRevision : Nat
  tags : Array String
  /-- Compatibility discriminator for the current site layout. Schema-v4
  payloads contain only visible catalog entries, so this is always false. -/
  test : Bool
  submitter : String
  moduleName : String
  /-- Snapshot-side module name (e.g. `BenchmarkProblems.ProblemTwoPlusTwo`).
  Each problem now lives in its own per-problem `.lean` file under
  `benchmark-snapshot/BenchmarkProblems/`, so each one's `import` lines are
  scoped to that file alone. This is what we pass to Verso's anchor
  expander, and it tells us which file `loadSnapshotProblemFile` should
  read for this problem's anchor body lookups. -/
  snapshotModule : String
  holes : Array Hole
  notesText : Option String
  sourceText : Option String
  informalSolution : Option String
  challengePath : String
  sortIndex : Nat

instance : FromJson ProblemEntry where
  fromJson? json := do
    return {
      id := ← json.getObjValAs? String "id"
      title := ← json.getObjValAs? String "title"
      group := ← json.getObjValAs? String "group"
      status := ← json.getObjValAs? String "status"
      visible := ← json.getObjValAs? Bool "visible"
      statementRevision := ← json.getObjValAs? Nat "statement_revision"
      tags := ← json.getObjValAs? (Array String) "tags"
      test := ← json.getObjValAs? Bool "test"
      submitter := ← json.getObjValAs? String "submitter"
      moduleName := ← json.getObjValAs? String "module"
      snapshotModule := ← json.getObjValAs? String "snapshot_module"
      holes := ← json.getObjValAs? (Array Hole) "holes"
      notesText := (json.getObjValAs? String "notes").toOption
      sourceText := (json.getObjValAs? String "source").toOption
      informalSolution := (json.getObjValAs? String "informal_solution").toOption
      challengePath := ← json.getObjValAs? String "challenge_path"
      sortIndex := ← json.getObjValAs? Nat "sort_index"
    }

structure ProblemsPayload where
  schemaVersion : Nat
  generatedAt : String
  benchmark : BenchmarkInfo
  problems : Array ProblemEntry

instance : FromJson ProblemsPayload where
  fromJson? json := do
    return {
      schemaVersion := ← json.getObjValAs? Nat "schema_version"
      generatedAt := ← json.getObjValAs? String "generated_at"
      benchmark := ← json.getObjValAs? BenchmarkInfo "benchmark"
      problems := ← json.getObjValAs? (Array ProblemEntry) "problems"
    }

structure LeaderboardSummary where
  models : Nat
  submitters : Nat
  problemAuthors : Nat
  problems : Nat
  mainProblems : Nat
  testProblems : Nat
deriving Inhabited, Quote, Repr

instance : FromJson LeaderboardSummary where
  fromJson? json := do
    return {
      models := ← json.getObjValAs? Nat "models"
      submitters := ← json.getObjValAs? Nat "submitters"
      problemAuthors := ← json.getObjValAs? Nat "problem_authors"
      problems := ← json.getObjValAs? Nat "problems"
      mainProblems := ← json.getObjValAs? Nat "main_problems"
      testProblems := ← json.getObjValAs? Nat "test_problems"
    }

structure LeaderboardScore where
  solvedTotal : Nat
  solvedMain : Nat
  solvedTest : Nat
  display : String
deriving Quote, Inhabited, Repr

instance : FromJson LeaderboardScore where
  fromJson? json := do
    let total ← json.getObjValAs? Nat "solved_total"
    return {
      solvedTotal := total
      solvedMain := ← json.getObjValAs? Nat "solved_main"
      solvedTest := ← json.getObjValAs? Nat "solved_test"
      display := (json.getObjValAs? String "display").toOption.getD (toString total)
    }

structure SubmitterRef where
  user : String
  solvedTotal : Nat
deriving Quote, Inhabited, Repr

instance : FromJson SubmitterRef where
  fromJson? json := do
    return {
      user := ← json.getObjValAs? String "user"
      solvedTotal := ← json.getObjValAs? Nat "solved_total"
    }

structure PublicSolution where
  available : Bool
  url : Option String
deriving Quote, Inhabited, Repr

instance : FromJson PublicSolution where
  fromJson? json := do
    return {
      available := ← json.getObjValAs? Bool "available"
      url := (json.getObjValAs? String "url").toOption
    }

/-- Per-solve provenance. `user` is the GitHub login of the submitter who
solved the problem; multiple submitters can contribute solves to the same
leaderboard row, so per-problem attribution lives here rather than on the
parent `LeaderboardEntry`. -/
structure Provenance where
  user : String
deriving Quote, Inhabited, Repr

instance : FromJson Provenance where
  fromJson? json := do
    return {
      user := ← json.getObjValAs? String "user"
    }

structure SolvedProblem where
  problemId : String
  solvedAt : String
  rarityRank : Nat
  publicSolution : PublicSolution
  provenance : Provenance
  productionDescription : Option String
deriving Quote, Inhabited, Repr

instance : FromJson SolvedProblem where
  fromJson? json := do
    return {
      problemId := ← json.getObjValAs? String "problem_id"
      solvedAt := ← json.getObjValAs? String "solved_at"
      rarityRank := ← json.getObjValAs? Nat "rarity_rank"
      publicSolution := ← json.getObjValAs? PublicSolution "public_solution"
      provenance := ← json.getObjValAs? Provenance "provenance"
      productionDescription := (json.getObjValAs? String "production_description").toOption
    }

structure LeaderboardEntry where
  rank : Nat
  modelName : String
  submitterCount : Nat
  score : LeaderboardScore
  firstSolvedAt : String
  lastSolvedAt : String
  submitters : Array SubmitterRef
  notableProblemIds : Array String
  uniqueProblemIds : Array String
  solvedProblems : Array SolvedProblem
deriving Quote, Inhabited, Repr

instance : FromJson LeaderboardEntry where
  fromJson? json := do
    return {
      rank := ← json.getObjValAs? Nat "rank"
      modelName := ← json.getObjValAs? String "model_name"
      submitterCount := ← json.getObjValAs? Nat "submitter_count"
      score := ← json.getObjValAs? LeaderboardScore "score"
      firstSolvedAt := ← json.getObjValAs? String "first_solved_at"
      lastSolvedAt := ← json.getObjValAs? String "last_solved_at"
      submitters := ← json.getObjValAs? (Array SubmitterRef) "submitters"
      notableProblemIds := ← json.getObjValAs? (Array String) "notable_problem_ids"
      uniqueProblemIds :=
        (json.getObjValAs? (Array String) "unique_problem_ids").toOption.getD #[]
      solvedProblems := ← json.getObjValAs? (Array SolvedProblem) "solved_problems"
    }

structure LeaderboardPayload where
  schemaVersion : Nat
  generatedAt : String
  benchmark : BenchmarkInfo
  summary : LeaderboardSummary
  entries : Array LeaderboardEntry

instance : FromJson LeaderboardPayload where
  fromJson? json := do
    return {
      schemaVersion := ← json.getObjValAs? Nat "schema_version"
      generatedAt := ← json.getObjValAs? String "generated_at"
      benchmark := ← json.getObjValAs? BenchmarkInfo "benchmark"
      summary := ← json.getObjValAs? LeaderboardSummary "summary"
      entries := ← json.getObjValAs? (Array LeaderboardEntry) "entries"
    }

def problemsJsonPath : System.FilePath :=
  "site-data/problems.json"

def leaderboardJsonPath : System.FilePath :=
  "site-data/leaderboard.json"

def leaderboardPreviewJsonPath : System.FilePath :=
  "site-data/leaderboard-preview.json"

/-- Per-problem snapshot file under `benchmark-snapshot/BenchmarkProblems/`.
The snapshot generator emits one Lean module per problem, with the
source author's exact `import` lines at the top of that file. The
module name is `BenchmarkProblems.Problem<CamelId>`; we strip the
`BenchmarkProblems.` prefix to derive the on-disk basename. -/
def snapshotProblemFilePath (snapshotModule : String) : System.FilePath :=
  let basename :=
    if snapshotModule.startsWith "BenchmarkProblems." then
      snapshotModule.drop "BenchmarkProblems.".length
    else
      snapshotModule
  s!"benchmark-snapshot/BenchmarkProblems/{basename}.lean"

def parseProblemsPayload : TermElabM ProblemsPayload := do
  let raw ← IO.FS.readFile problemsJsonPath
  let json ←
    match Json.parse raw with
    | .ok json => pure json
    | .error err => throwError "Failed to parse {problemsJsonPath}: {err}"
  match FromJson.fromJson? json with
  | .ok payload => pure payload
  | .error err => throwError "Failed to decode {problemsJsonPath}: {err}"

def parseLeaderboardPayloadAt (path : System.FilePath) : TermElabM LeaderboardPayload := do
  let raw ← IO.FS.readFile path
  let json ←
    match Json.parse raw with
    | .ok json => pure json
    | .error err => throwError "Failed to parse {path}: {err}"
  match FromJson.fromJson? json with
  | .ok payload => pure payload
  | .error err => throwError "Failed to decode {path}: {err}"

def parseLeaderboardPayload : TermElabM LeaderboardPayload :=
  parseLeaderboardPayloadAt leaderboardJsonPath

def parseLeaderboardPreviewPayload : TermElabM LeaderboardPayload :=
  parseLeaderboardPayloadAt leaderboardPreviewJsonPath

def loadSnapshotProblemFile (snapshotModule : String) : TermElabM String :=
  IO.FS.readFile (snapshotProblemFilePath snapshotModule)

def validateProblems (payload : ProblemsPayload) : TermElabM (Array ProblemEntry) := do
  if payload.schemaVersion != 4 then
    throwError "Unsupported problems schema version {payload.schemaVersion}; expected 4"
  let mut seen : Std.HashSet String := {}
  for problem in payload.problems do
    if problem.id.trimAscii.isEmpty then
      throwError "Encountered a problem with an empty id"
    if problem.title.trimAscii.isEmpty then
      throwError "Problem '{problem.id}' is missing a title"
    if problem.group.trimAscii.isEmpty then
      throwError "Problem '{problem.id}' is missing a catalog group"
    if problem.status.trimAscii.isEmpty then
      throwError "Problem '{problem.id}' is missing a catalog status"
    if !problem.visible then
      throwError "Hidden problem '{problem.id}' leaked into the public problems payload"
    if problem.statementRevision == 0 then
      throwError "Problem '{problem.id}' has statement_revision 0"
    if problem.holes.isEmpty then
      throwError "Problem '{problem.id}' has no holes"
    if seen.contains problem.id then
      throwError "Duplicate problem id '{problem.id}' in {problemsJsonPath}"
    seen := seen.insert problem.id
  pure <| payload.problems.qsort (fun a b => a.sortIndex < b.sortIndex)

def holeAnchorId (problemId : String) (hole : Hole) : String :=
  s!"{problemId}__{hole.basename}"

/-- Look up one hole's anchor body in the per-problem snapshot file's
contents. The anchor name is `<problem-id>__<basename>`. Returns the
trimmed body so callers can use it for plain-text fallbacks. -/
def anchorSourceText (snapshotModule : String) (fileText : String)
    (problemId : String) (hole : Hole) : TermElabM String := do
  let anchorId := holeAnchorId problemId hole
  let path := snapshotProblemFilePath snapshotModule
  -- Trailing newline pins the match to the full anchor line; without it,
  -- a basename like `genus` would prefix-match `genus_eq_zero_iff_homeo`.
  let startMarker := s!"-- ANCHOR: {anchorId}\n"
  let endMarker := s!"-- ANCHOR_END: {anchorId}\n"
  let parts := fileText.splitOn startMarker
  let some rest := parts[1]?
    | throwError "Anchor '{anchorId}' not found in {path}"
  if parts.length != 2 then
    throwError "Anchor '{anchorId}' appears multiple times in {path}"
  let rest := rest.dropWhile (· == '\n') |>.toString
  let bodyParts := rest.splitOn endMarker
  let some body := bodyParts[0]?
    | throwError "Anchor '{anchorId}' is missing its body in {path}"
  if bodyParts.length < 2 then
    throwError "Anchor '{anchorId}' is missing its closing marker in {path}"
  pure body.trimAscii.toString

def runPageDocElab (act : DocElabM α) : TermElabM α := do
  let ctx ← DocElabContext.fromGenreTerm (← `(Page)) `LeaderboardSite.anchorDoc
  let initDocState : DocElabM.State := { highlightDeduplicationTable := .some {} }
  let initPartState : PartElabM.State := .init (Syntax.mkStrLit "Page") (Syntax.mkStrLit "Page")
  let (result, _) ← DocElabM.run ctx initDocState initPartState act
  pure result

/-- Build a `TSyntax \`term` for one hole's Verso anchor. When elaborated,
this expands into a deeply-nested `Block Page` value carrying the
highlighted source. Each call yields a fresh expression tree. -/
def inlineAnchorTerm (fileText : String) (problem : ProblemEntry) (hole : Hole) :
    TermElabM (TSyntax `term) := do
  -- Use the per-problem module name from problems.json so Verso's
  -- anchor expander reads from the right `Problem<CamelId>:highlighted`
  -- artifact.
  let moduleName := Lean.mkIdent problem.snapshotModule.toName
  let anchorId := holeAnchorId problem.id hole
  let anchorName := Lean.mkIdent <| Lean.Name.mkSimple anchorId
  let args : Array Verso.Doc.Arg := #[
    .anon (.name anchorName),
    .named .missing (Lean.mkIdent `module) (.name moduleName)
  ]
  let expected := Lean.Doc.mkVersoCodeBlockFrom .missing
    (← anchorSourceText problem.snapshotModule fileText problem.id hole)
  let terms ← runPageDocElab <| Verso.Code.External.anchor args expected
  match terms[0]? with
  | some term => pure term
  | none => throwError "Anchor expander for '{anchorId}' returned no block"

/-- Stable top-level constant name carrying one hole's anchor block.
Each anchor lives in its own `def` so the page that uses them stays
tractable for the Lean code generator (otherwise inlining 24+ Verso
anchor expressions into a single problem fragment overflows codegen
recursion). -/
def anchorConstName (problemId : String) (hole : Hole) : Lean.Name :=
  let leaf := s!"_anc_{problemId}__{hole.basename}"
  (((Lean.Name.mkSimple "LeaderboardSite").str "Pages").str "Anchors").str leaf

/-- Identifier referring to the top-level constant declared by
`register_problem_anchors` for this hole. -/
def anchorConstIdent (problemId : String) (hole : Hole) : Lean.Ident :=
  Lean.mkIdent (anchorConstName problemId hole)

/-- One identifier reference per hole, in source order. The identifier
points at the constant declared by `register_problem_anchors`. -/
def anchorBlockTerms (problem : ProblemEntry) : Array (TSyntax `term) :=
  problem.holes.map fun hole => ⟨anchorConstIdent problem.id hole⟩

end LeaderboardSite.Data
