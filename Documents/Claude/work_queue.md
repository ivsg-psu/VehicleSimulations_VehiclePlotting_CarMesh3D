# Work queue: CarMesh3D   (updated 2026-12-02 01:55)
Next IDs: Q122 · S001 · W013 · D003 · T115 · B001 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. Moved here 2026-12-02 from the chat session's queue (`Project_CarMesh3D\Documents\Claude\work_queue.md`, 01:5x) when CarMesh3D moved to Claude Code; Q and T numbers continue from Q120 and T114b. -->

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- (nothing: first Claude Code session starts here)

## Next
*Ordered. Format: `W### [P1|P2|P3] Title — done when: … — links: Q/D/B IDs`*
- W012 [P1] At the next push or merge, correct commit `77fe095`'s message (pushed 12-08 02:11 on `sean/kit-update-2026-12-08` with another repo's work-queue message; it cannot be amended) — done when: the next commit or PR/merge description includes the line "Corrects the message of 77fe095, which should have said:" followed by Sean's text (12-08 02:16):
  ```
  Kit repo rules brought up to date (W043)

  - .claude/settings.json: the two KIT-D053 branch rules (no plain
    git switch -c; claude/ branches made with --no-track), git commit -F
    allowed, its own Project_CarMesh3D work folder allowed, Accept edits
    by default.
  - CLAUDE.md: the kit's change-request line (shared Requests folder).
  Made by the kit's update_repo_kit.ps1; the repo's own rules and hooks
  unchanged.
  ```
- W001 [P1] The painter's save question into `shell_dev` — done when: when Sean's CarMesh3D windows are closed (ask first), `Project_CarMesh3D\scratch\paintSave_dev\fcn_CarMesh3D_paintLabels.m` and `script_test_fcn_CarMesh3D_paintLabels_saveKeeps.m` are copied into `scratch\shell_dev` (old painter backed up as `.bak_HHMM`), both added to `tools\zz_deploy_shell.m`'s list, and T115 is posted (Revert to start in "Mark lamps and glass", Save, check the question). Tested 11-30 13:22: new test PASS (22 s), shell_dev's painter test PASS (388 s). Runner: `tools\zz_run_paint.m`. — links: Q120, G44
- W002 [P1] Rework the main window ladder's marks — done when: a green check means the gate passed, not only that a file exists (Build, Name each lamp, Wire, Review rows confuse; T110 picture, 11-30 08:20). Not started.
- W003 [P2] The "View" window — done when: built as the Labels viewer opened with defaults (photos off, turning bar hidden), same options and icons. — links: Q119 (Sean 11-30 09:06)
- W004 [P2] Next deploy and push — done when: `zz_deploy_shell(true)` copies `shell_dev` into the repo on a `claude/...` branch (saveOnClose and painter tests added to its list), committed and pushed with normal git, and Sean has merged. Not `zzGit` (D002).
- W005 [P2] Move the MATLAB and GUI lessons into GUI rules section G, and naming C5-C9 and E1-E3 into the naming table; fix GUI rule G7's pointer to `claude/how_we_work.md` — done when: both files hold them and nothing points to `claude/`. — links: D002 (Q163 A, Q164 A)
- W006 [P2] Decide the dev-folder pattern in Code — done when: Sean has chosen between keeping `scratch\shell_dev` + `zz_deploy_shell` (Sean's open MATLAB keeps running the repo's files undisturbed) and developing on the `claude/` branch in the repo (simpler, but switching branches changes files under Sean's open GUIs). Ask as a Q.
- W007 [P3] Odd glass in the brightest red possible (care: tail and brake lamps are red too). Sean 11-30 10:4x.
- W008 [P3] Layout picker (one click, a default per phase); AnswerGUI "Copy screen" / "Copy window"; global turn switch if T113 wants it; the checks after gate 2; lamp-functions changes (Q106 notes, review-note pop-ups, the V&V core-lamp check).
- W009 [P3] The painter rewrites paint-edit names in its own words, so a note written into a name is lost on the next save. Later: a note field.
- W010 [P3] Turn Faces Outward: faces at the top of a wheel arch stay red after the suggested flips (Sean's picture 11-30 10:55).
- W011 [P3] The old `Documents/work queue.md` (last updated 11-24) and `Project_CarMesh3D\how_we_work.md` (11-22) to the Recycle Bin, with Sean's OK. — links: D002 (M28, M35)

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Next or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Full text of every open Q and T: the answer queue (`Project_CarMesh3D\answerQueue\openItems.json`; snapshot `Project_CarMesh3D\Documents\Claude\open_items_snapshot_2026_12_02.json`). None is changed, closed or renumbered without Sean's permission (Sean, 12-02 01:41).*
- Q121 (12-08 02:14): are Sean's CarMesh3D windows closed, so Claude can start W001 (copy the painter fix into `scratch\shell_dev`)? A yes, start W001; B no, start W005 (docs only, no MATLAB windows touched); C something else first.
- Q120 (11-30 13:12): did Sean press Revert to start or Revert to a save... in "Mark lamps and glass" before his 10:41 save? A Revert to start, B Revert to a save, C no revert, D not sure.
- Whether `Utilities\quietFigures\figure.m` (now `scratch\shell_dev\quietFigures\figure.m`) goes into git: the repo's `.gitignore` leaves out `Utilities`.
- Disconnect Downloads from the chat sessions; T97's error text; the 10C tag.

### Tests to run
*T-step numbers and where they are.*
- T114b (11-30 11:58): faces saved with the new question in Turn Faces Outward, then Build and its progress box.
- T113: turning together; is the global "turn all together" switch still wanted?
- T112: odd glass shown orange: note or stop?
- T111: windows round 2 (Arrange edge to edge, one of each viewer but Labels, thin headlamp icon, photos Off/On).
- T110: the end-to-end practice run; stopped at Build (fixed since; T114b covers it). Turn Faces Outward drag fix (11-29 01:12) not yet confirmed.
- Last: the Fit's end-to-end run on the real Fit (closes 1G).

## Blocked
- W001 and every copy into `shell_dev`: Sean's CarMesh3D windows must be closed first (ask; the process list cannot tell a GUI from a plain MATLAB).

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
- 2026-12-02 Project set up from Claude_BrennanStarterKit (core, matlab); moved from the Claude app to Claude Code (D002).
- 2026-11-30 Main window and children deployed and pushed: `3619e0c..dd3afd9` (11:54), `dd3afd9..c482cb0` (12:03: the Fit's badge faces, G44, the face-save test). Build runs in a second MATLAB with a progress box.
- 2026-11-30 AnswerGUI repo pushed by Sean (12:08).
