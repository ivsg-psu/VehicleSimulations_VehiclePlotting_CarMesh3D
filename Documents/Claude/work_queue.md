# Work queue: CarMesh3D   (updated 2026-12-08 04:45)
Next IDs: Q129 · S001 · W016 · D006 · T116 · B001 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. Moved here 2026-12-02 from the chat session's queue (`Project_CarMesh3D\Documents\Claude\work_queue.md`, 01:5x) when CarMesh3D moved to Claude Code; Q and T numbers continue from Q120 and T114b. -->

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- (nothing: first Claude Code session starts here)

## Next
*Ordered. Format: `W### [P1|P2|P3] Title — done when: … — links: Q/D/B IDs`*
- W002 [P1] Rework the main window ladder's marks — done when: a green check means the gate passed, not only that a file exists (Build, Name each lamp, Wire, Review rows confuse; T110 picture, 11-30 08:20). Cause found 12-08: in `fcn_CarMesh3D_main` the action mark (`fcn_INTERNAL_marks`, a file saved) uses the same green check as a passed gate (`fcn_INTERNAL_markStyle`). Built 04:48 in `scratch\shell_dev` on Q123's default A (Sean away, "GO any items can be done offline" 04:47): a done action is a gray dot; Help names both marks; main's test checks it; design note in `shell_dev\docs`. Backups `.bak_0448`. Test from shell_dev (runner `tools\zz_run_shellDevTests.m`, log `scratch\W002_tests_log.txt`, `which` = shell_dev): `script_test_fcn_CarMesh3D_main` PASS (674 s), no timers left. If Sean picks B or C, redo from there; on A, a T-step to see it in the real window, then deploy with W004.
- W013 [P1] Needless rebuild (Sean 12-10 12:49: "the mesh rebuilt each time after verification, even when there were no changes") — done when: Build and Review are judged by what their inputs hold (fingerprints), not file times, and Commit rebuilds only when an input changed. Found 12-10: `fcn_INTERNAL_marks` in `fcn_CarMesh3D_main` marks Build out of date when `labelEdits`, `faceFlips` or the script has a newer file time than the mesh; Commit then builds first (`commitWork`). The painter rewrites `labelEdits` on every Save, changed or not, and Turn Faces Outward rewrites `faceFlips` with a new `SavedOn`, so a Save with nothing changed forces a rebuild; the rebuild then marks Review out of date by time (Fit: review 16:50:05, mesh 16:50:40), though all 6 answers' fingerprints still match. Also Wire the lamps: lamp functions 16:48:45 < labels 16:48:53 = "out of date" by time. Q126 A (D003): a fingerprint record of the inputs per build; editors skip unchanged saves. To build in `shell_dev`. Log: `Project_CarMesh3D\scratch\fitStatus_log.txt`.
- W014 [P1] Placeholder gates turn green when their step is done (Sean 12-10 12:49: not lighting them "implies that the user needs to go back rather than progress") — done when: gates 3-6 (match specs, every lamp has a kind, every lamp wired, sign off), whose checks are not built, pass when their row's step is done, and the tooltip says so. Today `refresh` leaves them gray and skips them. Q127 A (D004): each passes when its step is done; tooltip says implied. In `shell_dev` with W002.
- W015 [P1] The Fit ready for AnimateCar3D — done when: the Fit's files committed from the main window on 12-08 (16 changed, `faceFlips` and `versions\` new) are in git and merged. V&V state 12-10: Approved by SNB10 12-08 16:50:05; 6 answered (Normals "Accept"), Realism skipped; all 6 fingerprints match the committed mesh; both built gates Yes; dimensions 12 of 12; gate mesh 0 faces in; final built mesh 190 of 16,385 told faces in (1.2%, under the 3% allowance). Q128 A (D005): committed `fa0184a` on `claude/2026-12-08-session`, pushed 12-10 13:01; waiting on Sean's merge.
- W003 [P2] The "View" window — done when: built as the Labels viewer opened with defaults (photos off, turning bar hidden), same options and icons. Checked 12-08: `fcn_CarMesh3D_viewLabels` has no option yet for photos off or for hiding a "turning bar", and which control the turning bar is (the photo dial? the turn-together rail button?) is not written down: ask Sean before building. — links: Q119 (Sean 11-30 09:06)
- W004 [P2] Next deploy and push — done when: `zz_deploy_shell(true)` copies `shell_dev` into the repo on a `claude/...` branch (saveOnClose and painter tests added to its list), committed and pushed with normal git, and Sean has merged. Not `zzGit` (D002).
- W005 [P2] Move the MATLAB and GUI lessons into GUI rules section G, and naming C5-C9 and E1-E3 into the naming table; fix GUI rule G7's pointer to `claude/how_we_work.md` — done when: both files hold them and nothing points to `claude/`. Edits drafted 12-08 (`Project_CarMesh3D\scratch\W005_draft_edits.md`); waiting on Q124 (design files: DONE EDITING rule). Other `claude/...` pointers remain in the paintLabels, reviewVehicle and VandV design files and two code comments (history notes; not in W005's scope). — links: D002 (Q163 A, Q164 A)
- W006 [P2] Decide the dev-folder pattern in Code — done when: Sean has chosen between keeping `scratch\shell_dev` + `zz_deploy_shell` (Sean's open MATLAB keeps running the repo's files undisturbed) and developing on the `claude/` branch in the repo (simpler, but switching branches changes files under Sean's open GUIs). Ask as a Q.
- W007 [P3] Odd glass in the brightest red possible (care: tail and brake lamps are red too). Sean 11-30 10:4x. Checked 12-08: today's orange `[1 0.45 0]` (`fcn_CarMesh3D_assess_lampsAndGlass`, lines 197 and 201) is nearly the turn-signal label `[1 0.5 0]`; pure red `[1 0 0]` is nearly the tail/brake label `[0.9 0 0]` (`fcn_CarMesh3D_lampTypes`). Needs a comparison sheet and Sean's pick before building.
- W008 [P3] Layout picker (one click, a default per phase); AnswerGUI "Copy screen" / "Copy window"; global turn switch if T113 wants it; the checks after gate 2; lamp-functions changes (Q106 notes, review-note pop-ups, the V&V core-lamp check).
- W009 [P3] The painter rewrites paint-edit names in its own words, so a note written into a name is lost on the next save. Later: a note field.
- W010 [P3] Turn Faces Outward: faces at the top of a wheel arch stay red after the suggested flips (Sean's picture 11-30 10:55).
- W011 [P3] The old `Documents/work queue.md` (last updated 11-24) and `Project_CarMesh3D\how_we_work.md` (11-22) to the Recycle Bin, with Sean's OK. — links: D002 (M28, M35)

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Full text of every open Q and T: the answer queue (`Project_CarMesh3D\answerQueue\openItems.json`; snapshot `Project_CarMesh3D\Documents\Claude\open_items_snapshot_2026_12_02.json`). None is changed, closed or renumbered without Sean's permission (Sean, 12-02 01:41).*
- Q123 (12-08 04:44, W002): which marks the main window's ladder shows, so a green check always means a gate passed? A green only for a gate's Yes, a done action a gray dot (recommended); B no action marks; C an action's check green only once its gate passed. Sheet: `Project_CarMesh3D\scratch\Q123_ladderMarks_sheet.html`. Default A built 04:48 in `shell_dev` while Sean was away (still open: his answer stands).
- Q124 (12-08 04:44, W005): may Claude apply the drafted edits (`Project_CarMesh3D\scratch\W005_draft_edits.md`) to the GUI rules file and the naming table? A yes, apply now (recommended); B Sean reads the draft first; C keep the table's C8, add the agreed C8 as C10.
- Q125 (12-08 17:00, asked in the chat): `answerQueue\answers.jsonl` has no answer after 2026-11-30 11:00, though T110-T115, Q120, Q123 and Q124 are open in `openItems.json`. Is the window open and writing to that folder? A Claude takes one screenshot (computer use) to check (recommended); B Sean checks and says; C the window is closed: answer in the chat for now. **Answered A (12-08 17:0x).** Result (12-09 01:00): the screenshot could not show MATLAB's windows (they belong to `matlab.exe`, which is not the granted "MATLAB R2025b"); Sean declined access to `matlab.exe`. Still unknown whether the window is open: Sean to check.
- Q120 (11-30 13:12): did Sean press Revert to start or Revert to a save... in "Mark lamps and glass" before his 10:41 save? A Revert to start, B Revert to a save, C no revert, D not sure.
- Whether `Utilities\quietFigures\figure.m` (now `scratch\shell_dev\quietFigures\figure.m`) goes into git: the repo's `.gitignore` leaves out `Utilities`.
- Disconnect Downloads from the chat sessions; T97's error text; the 10C tag.

### Tests to run
*T-step numbers and where they are.*
- T115 (12-08 04:26): the painter's new save question (Revert to start, Save; wording, order of the choices, default). Painter from `scratch\shell_dev`, on a temporary copy of the Fit.
- T114b (11-30 11:58): faces saved with the new question in Turn Faces Outward, then Build and its progress box.
- T113: turning together; is the global "turn all together" switch still wanted?
- T112: odd glass shown orange: note or stop?
- T111: windows round 2 (Arrange edge to edge, one of each viewer but Labels, thin headlamp icon, photos Off/On).
- T110: the end-to-end practice run; stopped at Build (fixed since; T114b covers it). Turn Faces Outward drag fix (11-29 01:12) not yet confirmed.
- Last: the Fit's end-to-end run on the real Fit (closes 1G).

## Blocked
- Every copy into `shell_dev`: Sean's CarMesh3D windows must be closed first (ask; the process list cannot tell a GUI from a plain MATLAB).

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none recorded as B-items yet; the open findings are W009, W010)

## Parked / Someday
- LargeData backup check: design in the claude.ai project's `claude/largeData_check.md`. The weekly check starts its own chat (it ran 11-30 10:16 to 11:58 beside the main one without Sean knowing): such sessions should name themselves and never edit code, git or a vehicle (proposed, not decided).
- Sandbox the MATLAB connector in a separate Windows account (Sean, 11-28 08:39), after the AnimateCar3D work.
- AnswerGUI: a button that fills in an answer's details from the chat (Sean, 11-30 11:51).
- The long history and older "Parked / Someday" list: the claude.ai project's `claude/work_queue.md`.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none yet)

## Done (last two weeks)
- 2026-12-08 ~~W001~~ The painter's save question is in `scratch\shell_dev` (Q121 A: Sean's windows closed, 04:16). Old painter kept as `fcn_CarMesh3D_paintLabels.m.bak_0417`; copies checked byte for byte; revision-history entry added; `script_test_fcn_CarMesh3D_paintLabels_saveKeeps.m` added to `tools\zz_deploy_shell.m`. Tests from shell_dev (runner `tools\zz_run_paintShellDev.m`, log `scratch\W001_tests_log.txt`, `which` = shell_dev): saveKeeps PASS (19 s), paintLabels PASS (313 s), no timers left. T115 posted 04:26.
- 2026-12-08 ~~W012~~ Commit `77fe095`'s wrong message (another repo's work-queue text) corrected in `d70d59b`'s message, Sean's text of 02:16; merged to `main` by Sean as PR #2 (`56b4286`). Claude's work continues on `claude/2026-12-08-session` (made 03:28 from `origin/main`, `--no-track`).
- 2026-12-02 Project set up from Claude_BrennanStarterKit (core, matlab); moved from the Claude app to Claude Code (D002).
- 2026-11-30 Main window and children deployed and pushed: `3619e0c..dd3afd9` (11:54), `dd3afd9..c482cb0` (12:03: the Fit's badge faces, G44, the face-save test). Build runs in a second MATLAB with a progress box.
- 2026-11-30 AnswerGUI repo pushed by Sean (12:08).
