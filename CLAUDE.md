# CarMesh3D   (project code CM3D)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-02. Filled in 2026-12-02 by the kit session from the CarMesh3D move table (kit docs/carmesh3d_move_to_code_2026-12-02.md). Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): creates branches, merges into main, approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 🥅 CarMesh3D**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 🥅 CarMesh3D·UI. Was 🟩 until 2026-12-11 (Sean, 00:41). -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open
- (none known for this repo; only Sean adds to this list)

## Git
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json; .claude/settings.owner-commits.json is the kit's copy of the "owner commits" version. add_kit_to_repo.ps1 -GitMode owner already used it; to switch to owner commits later, the repo owner copies it over settings.json. Details: skill git-workflow. -->
- **File sizes, per file (stricter than the kit; Sean 2026-11-26, kept 2026-12-02 Q160 A):** a static file (written once: downloaded models, raw meshes, pictures) over **10 MB** goes to `LargeData/`, never committed; a file already in git that grows past 20 MB, or a dynamic file (label fixes, reviews, lamp functions, history .mat) past 10 MB: stop and discuss with Sean. Exceptions are recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). `LargeData/` is backed up by Sean, by hand (about weekly and at releases); Claude reminds him after major data changes.
- Branches only: `zzGit.m` (in `Project_CarMesh3D\tools`) and its push-to-`main` rules are retired for Code sessions (D: Q165 A, 2026-12-02); git runs normally, under skill `git-workflow`.

## Purpose
Sparse, correctly scaled 3D vehicle meshes for plotting and animation in MATLAB: a downloaded model becomes a light mesh that matches published dimensions, has outward normals, vehicle colors and see-through glass, and animates fast (wheels roll, steer and slip; the body rolls and pitches; lights switch). Simple enough for undergraduates to add a vehicle from public data. One vehicle at a time; scenes with many vehicles are AnimateCar3D's.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (handoff and queue are printed at session start by the hook in `.claude/settings.json`).
- Paths on this computer (where this repo is, Claude's work folder `Project_CarMesh3D`, GitHub Desktop's git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_CarMesh3D_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: `script_demo_CarMesh3D.m` (installs DebugTools; its menu opens every tool). Animation: `script_demo_CarMesh3D_animation.m`.
- Tests: never in the shared MATLAB. Write `Project_CarMesh3D\scratch\claudeRun_<what>.m` that calls `zzA_runQuiet(<test files>, <log file>)` (in `Project_CarMesh3D\tools`), and run it with `matlab -batch "claudeRun_<what>" -sd "<Project_CarMesh3D>\scratch"` (pre-approved; no window). `zzA_runQuiet` puts the repo first on the path: for a dev copy (`scratch\shell_dev`, `scratch\paintSave_dev`) use the `zz_run_*` runners in `tools`, which put the dev folder first and log `which`. Read the log for PASS / FAIL. The full suite once, at the end of a batch.
- No dev copies (D031, 2026-12-27): the main window and its children are developed directly in the repo on the `claude/` branch. Before editing a file of a window that is open (listed in `Working\openWindows`), Claude asks Sean to close it. The old dev folder `Project_CarMesh3D\scratch\shell_dev` and `tools\zz_deploy_shell.m` are retired once Claude has checked that the dev folder holds nothing the repo lacks.
- Tests for Sean (T-items): post each with `zzPostItem` (`Project_CarMesh3D\tools`) from a `claudeRun_postItem_<ID>.m` run the same way, then give in the chat the text it returns (Q161 A). Answered items come off with `zzPostItem([], Remove={...})`. Questions (Q-items) go out as clickable options in the chat and are recorded in `Documents/Claude/decisions.md` (D030, 2026-12-27).

## Layout (only what differs from the profile's standard)
- `Data/<Group>/<ID>/`: one folder per vehicle, holding everything about it (rule G40). `DataSomeday/`: vehicles not yet finished, same layout.
- `LargeData/`: every vehicle's downloaded model; never committed; copied in by each user.
- `Working/`: the main window's working copies and saved views, per computer, never committed.
- `Documents/`: design files `Documentation_CarMesh3D_GUIdesign_<function>.md`, the GUI rules, the naming table, body styles, the design-file template.

## Single sources ("one list in one place")
- GUI rules for every window: `Documents/Documentation_CarMesh3D_GUIdesign_rules.md` (P1-P6, G1-G44; section G holds the MATLAB and GUI lessons, Q163 A).
- Names and naming conventions C1-C9, E1-E3: `Documents/Documentation_CarMesh3D_namingTable.md` (Q164 A); checked by `fcn_CarMesh3D_checkNames`.
- Lamp types and colors: `fcn_CarMesh3D_lampTypes` (EDIT HERE). Review checks: the V&V assessments' own list, checked against its design file by `script_test_fcn_CarMesh3D_reviewChecks`.
- The list of vehicles is never stored: it is found by scanning `Data/`.

## Conventions for this repo
- Units and coordinates: meters; ISO 8855 vehicle frame (X forward, Y left, Z up), origin on the ground below the rear axle.
- Every T goes through the answer queue (`zzPostItem`), never only in the chat; every Q goes out as clickable options in the chat (D030). Item shape: Purpose, Summary, What is needed, Steps, Context.
- A T-step's MATLAB commands are on one line, start with `close all; clear functions; clc`, name the vehicle by its ID, and open the window at the thing to judge (`Start=`): rule G34.

## Testing (details: GUI rules G32-G37)
- Tests never write to a real vehicle's files: they use `fcn_CarMesh3D_makeDemoCopy`, with put-backs in `onCleanup`. GUIs are also tested on `2026_CarMesh3D_Sample_GUITestVehicle`.
- A test that touches a MATLAB preference (group `CarMesh3D`, shared with Sean's MATLAB) reads it first and restores that value; one it created, it removes.
- Tests press the real buttons (the control's own callback), not only the hooks; GUI tests check that no timer is left (`timerfindall`).
- Test scripts run in the base workspace, as a user does: safe only in a `matlab -batch` MATLAB, which is where Claude runs them.
- Test a rewrite in the repo (backup first) or from a folder holding only the files under test; check with `which` that the NEW file ran.

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- **AnimateCar3D** (path in `CLAUDE.local.md`): builds on CarMesh3D's functions and names. A rename here changes its calls in the same step (naming C6); its tests are in `zzA_suiteList`.
- **AnswerGUI** (path in `CLAUDE.local.md`): the answer-queue window's future repo (KIT-D007). Read only for now.

## Glossary
- Exemplar: a finished vehicle of a body style, refit to make a vehicle that has no model of its own.
- Label: what a face is (headlamp, glass); never what switches it. Signal: a control's state. Flag: true/false (naming C3).

## Gotchas
- A GUI left open from before its file was replaced runs the OLD code: ask Sean to restart it.
- Hidden windows here are limited to the screen's size (about 1028 px wide): larger layouts fail in a batch; that is the batch's limit, not a bug.
- Playback tests (`playLive`, `playScenario`) take the keyboard even hidden; large hidden app windows (the painter) have taken the cursor: only when Sean is away or says OK. Never `exportapp` a large window with many pictures (MATLAB hung for minutes).
- `exportapp` right after drawing can save a blank picture: `drawnow`, then pause about 1 s.
- MATLAB's `regexp` has no `\b`: use `\<`, `\>` or `(?![A-Za-z0-9_])`.
- A long test after a fix may be slow, not hung (paintLabels: 35 s to 339 s): compare with an older full run first.
