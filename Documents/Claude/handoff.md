# Handoff — 2026-12-02 01:55 ET   (kit session, for the first Claude Code session)
Was doing: moving CarMesh3D from the Claude app to Claude Code (D002). The kit was added 01:49; CLAUDE.md, CLAUDE.local.md, this file, work_queue.md and decisions.md filled in by the kit session. On Sean's branch `add_kit_to_repo`, uncommitted until Sean commits.
Files touched (uncommitted): CLAUDE.md, .claude/ (settings.json, settings.owner-commits.json, hooks/, rules/), Documents/Claude/ (all), .gitignore (3 lines). CLAUDE.local.md is git-ignored.
Running now: nothing
Next step: W001 (the painter fix into `shell_dev`), after asking Sean whether his CarMesh3D windows are closed. Read CLAUDE.md's Commands first: tests run with `matlab -batch`, never in the shared MATLAB.
Open questions: Q120
Waiting on the user: T110-T114b; Q120; the items under "Waiting on the user"
Gotchas found this session: a test "passes" against the old file when the dev folder is not first on the path: for a dev copy, use the `zz_run_*` runners (they put the dev folder first and log `which`), not `zzA_runQuiet` (repo first).
Commit message ready: none (Sean commits this move himself)
Context not carried over: the chat session's full history (its handoff: `Project_CarMesh3D\handoff_2026_12_02.md`; its queue and decisions: `Project_CarMesh3D\Documents\Claude\`). That handoff's section 0 describes the OLD rules (zzGit to main, wrapping numbers): ignore it; this repo's CLAUDE.md replaces it. Its sections 1-6 are current.
