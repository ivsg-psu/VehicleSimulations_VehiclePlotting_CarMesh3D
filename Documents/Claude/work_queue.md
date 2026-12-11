# Work queue: CarMesh3D   (updated 2026-12-11 03:00)
Next IDs: Q137 · S001 · W024 · D008 · T117 · B002 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook (first ~120 lines), so keep the important parts near the top and the file under ~150 lines. Claude updates the ID ledger in the same edit that assigns an ID. Moved here 2026-12-02 from the chat session's queue (`Project_CarMesh3D\Documents\Claude\work_queue.md`, 01:5x) when CarMesh3D moved to Claude Code; Q and T numbers continue from Q120 and T114b. Redrawn 2026-12-11 03:00 as the kit's priorities list (open items only, each tagged with who it needs; finished items moved to "Finished"). -->

## Priorities
*Open items only, highest first. Tag after the ID: Blocked (why, on whom) · Sean heavy · Sean light · Unattended. Details of each W are in "Details" below.*
### High
- [ ] T116 (Sean light) The main window's implied gates and marks, on a temporary copy of the Fit (W002, W013, W014; in `main` since PR #4).
- [ ] W002 (Sean light) The ladder's marks: built and merged on Q123's default A; waits on Q123 and T116.
### Medium
- [ ] W022 (Unattended) "Wire the lamps" judged by fingerprints, not file times (the part of W013 left undone).
- [ ] W005 (Sean light) GUI lessons into the GUI rules and naming table; waits on Q124.
- [ ] W006 (Sean light) The dev-folder pattern: `shell_dev` + deploy, or the `claude/` branch in the repo; a Q to Sean.
- [ ] W003 (Blocked: Sean to say which control the "turning bar" is) The "View" window.
### Low
- [ ] W010 (Sean light) Turn Faces Outward: wheel-arch faces stay red after the suggested flips (B001): not reproduced on the Fit 12-11; does Sean still see it, on which vehicle?
- [ ] W023 (Sean light) The Fit's built mesh: 126 rear faces point in, which the window cannot show; cause of 6 found (flips replayed before the overlay lift); fix A/B/C for Sean.
- [ ] W007 (Sean light) Odd glass in a red that cannot be mistaken for a lamp: comparison sheet made; waits on Q136.
- [ ] W009 (Sean light) The painter rewrites paint-edit names, so a note in a name is lost: cause found; options A/B/C for Sean.
- [ ] W011 (Sean light) Two old notes files to the Recycle Bin.
- [ ] W017 (Sean light) The Fit's review paint lost at the 12-08 save: put back or not (parked by Sean 12-10).
- [ ] W008 (Sean heavy) Layout picker, AnswerGUI copy buttons, global turn switch, checks after gate 2, lamp-functions changes.
- [ ] T115 (Sean light) The painter's save question. T114b, T113, T112, T111, T110 (Sean heavy): see "Tests to run".
### Someday
- [ ] W016 (Sean heavy) Named stages of label edits, set by the user.

## Now
*What Claude is actively doing; at most two items, each with what "done" looks like.*
- (2026-12-11 02:53, Sean away: "run all W items that would not require Sean's input") the Unattended items above, one at a time.

## Details
*Format: `W### [P1|P2|P3] Title — done when: … — links: Q/D/B IDs`*
- W002 [P1] Rework the main window ladder's marks — done when: a green check means the gate passed, not only that a file exists (Build, Name each lamp, Wire, Review rows confuse; T110 picture, 11-30 08:20). Cause found 12-08: in `fcn_CarMesh3D_main` the action mark (`fcn_INTERNAL_marks`, a file saved) uses the same green check as a passed gate (`fcn_INTERNAL_markStyle`). Built 12-08 04:48 on Q123's default A (Sean away): a done action is a gray dot; Help names both marks. Deployed with W013/W014 and merged (PR #4, `63528b9`, 12-10 17:08). If Sean picks B or C, redo from `shell_dev\fcn_CarMesh3D_main.m.bak_0448`; on A, T116 shows it.
- W022 [P2] "Wire the lamps" judged by fingerprints (W013's "Not changed": lamp functions older than the labels by file time = out of date; the Fit shows it, 16:48:45 vs 16:48:53, though nothing changed) — done when: the lamp-functions row is out of date only when the labels the lamp functions were made from have changed (D003), tested from `shell_dev`; deploy waits on Sean's windows closed (W018's list) and his merge.
- W003 [P2] The "View" window — done when: built as the Labels viewer opened with defaults (photos off, turning bar hidden), same options and icons. Checked 12-08: `fcn_CarMesh3D_viewLabels` has no option yet for photos off or for hiding a "turning bar", and which control the turning bar is (the photo dial? the turn-together rail button?) is not written down: ask Sean before building. — links: Q119 (Sean 11-30 09:06)
- W005 [P2] Move the MATLAB and GUI lessons into GUI rules section G, and naming C5-C9 and E1-E3 into the naming table; fix GUI rule G7's pointer to `claude/how_we_work.md` — done when: both files hold them and nothing points to `claude/`. Edits drafted 12-08 (`Project_CarMesh3D\scratch\W005_draft_edits.md`); waiting on Q124 (design files: DONE EDITING rule). Other `claude/...` pointers remain in the paintLabels, reviewVehicle and VandV design files and two code comments (history notes; not in W005's scope). — links: D002 (Q163 A, Q164 A)
- W006 [P2] Decide the dev-folder pattern in Code — done when: Sean has chosen between keeping `scratch\shell_dev` + `zz_deploy_shell` (Sean's open MATLAB keeps running the repo's files undisturbed) and developing on the `claude/` branch in the repo (simpler, but switching branches changes files under Sean's open GUIs). Ask as a Q. (Since W018, Claude can see which CarMesh3D windows are open, for windows opened after the 12-10 merge.)
- W007 [P3] Odd glass in the brightest red possible (care: tail and brake lamps are red too). Sean 11-30 10:4x. Checked 12-08: today's orange `[1 0.45 0]` (`fcn_CarMesh3D_assess_lampsAndGlass`, lines 197 and 201) is nearly the turn-signal label `[1 0.5 0]`; pure red `[1 0 0]` is nearly the tail/brake label `[0.9 0 0]` (`fcn_CarMesh3D_lampTypes`). Needs a comparison sheet and Sean's pick before building. Sheet made 12-11 03:0x (`Documents/Review_CarMesh3D_W007_OddGlassColour.md`, `Images/W007_oddGlass_candidates.png`; CIE76: pure red 9.6 from tail/brake, today's orange 6.7 from turn signal); Q136 posted to the answer queue.
- W008 [P3] Layout picker (one click, a default per phase); AnswerGUI "Copy screen" / "Copy window"; global turn switch if T113 wants it; the checks after gate 2; lamp-functions changes (Q106 notes, review-note pop-ups, the V&V core-lamp check).
- W009 [P3] The painter rewrites paint-edit names in its own words, so a note written into a name is lost on the next save. Later: a note field. **Cause found 12-11:** on opening, the painter turns every paint edit (an edit with only Name, Points, PointTolerance, Part, LightType, Hide, Unhide: `fcn_INTERNAL_isPaintEdit`) into per-face paint, keeping no name; on Save, `fcn_INTERNAL_paintEdits` (`fcn_CarMesh3D_paintLabels.m`, line 2681 in `shell_dev`) writes one edit per label, named `review: painted <label> (<n> faces)`. So the 11-30 name "Honda H badge was glass, a leftover from testing (Sean, 2026-11-30)" was lost at the 12-08 save, with its faces merged into the other trim paint (Q130). An edit with any other field (a Note, say) is kept exactly but can no longer be painted over. Options for Sean: A group faces on Save by label *and* the name they were loaded with, so a named edit keeps its name and its faces (new paint gets the default name); B a Note field the painter shows and keeps (W009's "later"); C as it is. Then W016 (named stages) builds on A or B.
- W010 [P3] Turn Faces Outward: faces at the top of a wheel arch stay red after the suggested flips (Sean's picture 11-30 10:55). B001: not reproduced on the Fit 12-11 (details under Bugs).
- W023 [P3] The Fit's built mesh has 126 faces pointing in, all at the rear lamps (found 12-11 by B001's probes): 120 the window cannot judge (on its mesh, the mesh before the build, the shape rule cannot tell their side, so they show gray, not red); 6 lamp faces the build turns back against the saved flips. V&V accepted the Fit with them (under 3%) — done when: the cause of the 6 is known (which build step turns them), and Sean has decided whether the window should judge the built mesh's sides too. Logs: `Project_CarMesh3D\scratch\B001_probe2_log.txt`, `B001_probe3_log.txt`. **Cause of the 6 found 12-11** (`scratch\claudeRun_W023_probe.m`, log `W023_probe_log.txt`): the window's mesh is the build's stage-1 cache, saved *after* `fcn_CarMesh3D_separateOverlays` lifts overlay faces 2 mm (the Fit's script, line 647), but the build replays the saved flips *before* that lift (line 640). So each saved point is 0.8 to 2.0 mm from where its face is at replay time; with 3 to 6 faces within the 5 mm tolerance (an overlay over the surface it lies on), the nearest face is another one. The 6 are at the rear, upper sides (x -0.22..-0.42 m, y ±0.63..0.75 m, z 0.97..1.07 m). The label fixes and lamp covers change no face's direction. Fix options for Sean (it changes the order agreed 11-27, "labels, directions, then what comes from them"): A the window saves each flip at the face's position before the lift (it knows each overlay face's lift); B `fcn_CarMesh3D_applyFaceFlips` picks, among the faces within the tolerance, the one whose direction the saved flip names (the saved normal's line), not only the nearest centre; C the build replays the flips again after the lift (the lift moves along each face's direction, so it would still lift these 6 the wrong way). A question to post when Sean is back.
- W017 [P3] The Fit's review paint lost at the 12-08 16:48 save (Q130 A: pictured in `Documents/Review_CarMesh3D_Q130_FitReviewPaint.md`; Q133, Sean 12-10 14:30: "park this for a low priority follow up later. The changes are so small that it's nearly impossible to see the differences, visually") — done when: Sean decides whether to put back the old paint (36 faces: badge trim, side markers, door-handle trim). The Fit goes to AnimateCar3D as merged; a later fix there goes as a change request.
- W011 [P3] The old `Documents/work queue.md` (last updated 11-24) and `Project_CarMesh3D\how_we_work.md` (11-22) to the Recycle Bin, with Sean's OK. — links: D002 (M28, M35)

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Details or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Full text of every open Q and T: the answer queue (`Project_CarMesh3D\answerQueue\openItems.json`; snapshot `Project_CarMesh3D\Documents\Claude\open_items_snapshot_2026_12_02.json`). None is changed, closed or renumbered without Sean's permission (Sean, 12-02 01:41).*
- Q123 (12-08 04:44, W002): which marks the main window's ladder shows, so a green check always means a gate passed? A green only for a gate's Yes, a done action a gray dot (recommended); B no action marks; C an action's check green only once its gate passed. Sheet: `Project_CarMesh3D\scratch\Q123_ladderMarks_sheet.html`. Default A built while Sean was away and now in `main` (still open: his answer stands).
- Q124 (12-08 04:44, W005): may Claude apply the drafted edits (`Project_CarMesh3D\scratch\W005_draft_edits.md`) to the GUI rules file and the naming table? A yes, apply now (recommended); B Sean reads the draft first; C keep the table's C8, add the agreed C8 as C10.
- Q125 (12-08 17:00, asked in the chat): `answerQueue\answers.jsonl` has no answer after 2026-11-30 11:00, though T110-T115, Q120, Q123 and Q124 are open in `openItems.json`. Is the window open and writing to that folder? **Answered A (12-08 17:0x).** Result (12-09 01:00): the screenshot could not show MATLAB's windows (they belong to `matlab.exe`, which is not the granted "MATLAB R2025b"); Sean declined access to `matlab.exe`. Still unknown whether the window is open: Sean to check. (Since W018, a window opened after the 12-10 merge lists itself in `Working\openWindows`.)
- Q136 (12-11 03:0x, W007): how should glass in an odd place be drawn in the Validate Import pictures? A pure red outlined in black (recommended: set apart from a red tail lamp by its outline, not by colour alone); B pure red (9.6 ΔE from the tail/brake label); C keep today's orange (6.7 ΔE from the turn-signal label). Sheet: `Documents/Review_CarMesh3D_W007_OddGlassColour.md`. In the answer queue.
- Q120 (11-30 13:12): did Sean press Revert to start or Revert to a save... in "Mark lamps and glass" before his 10:41 save? A Revert to start, B Revert to a save, C no revert, D not sure.
- Whether `Utilities\quietFigures\figure.m` (now `scratch\shell_dev\quietFigures\figure.m`) goes into git: the repo's `.gitignore` leaves out `Utilities`.
- Disconnect Downloads from the chat sessions; T97's error text; the 10C tag.

### Tests to run
*T-step numbers and where they are.*
- T116 (12-10 16:36, W013/W014/W002): the main window's implied gates and marks, on a temporary copy of the Fit. In `main` since PR #4 (`63528b9`, 12-10 17:08) and in both alpha releases. Sean's open MATLAB runs the new code after `clear functions` or a restart.
- T115 (12-08 04:26): the painter's new save question (Revert to start, Save; wording, order of the choices, default). In `main` since PR #4.
- T114b (11-30 11:58): faces saved with the new question in Turn Faces Outward, then Build and its progress box.
- T113: turning together; is the global "turn all together" switch still wanted?
- T112: odd glass shown orange: note or stop?
- T111: windows round 2 (Arrange edge to edge, one of each viewer but Labels, thin headlamp icon, photos Off/On).
- T110: the end-to-end practice run; stopped at Build (fixed since; T114b covers it). Turn Faces Outward drag fix (11-29 01:12) not yet confirmed.
- Last: the Fit's end-to-end run on the real Fit (closes 1G).

## Blocked
- Every copy into `shell_dev` or deploy into the repo: Sean's CarMesh3D windows must be closed first. Since W018 (merged 12-10 17:08), windows opened after Sean's MATLAB loaded that code list themselves in `Working\openWindows`; windows opened before do not.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- B001 Turn Faces Outward: wheel-arch faces stay red after the suggested flips   (reported 2026-11-30 10:55 by Sean, a picture; recorded 2026-12-11 03:0x by Claude, W010)
  Symptom: faces at the top of a wheel arch still show red (pointing in) after the suggested faces were flipped.
  Expected: after "Select the suggested faces" and Apply, no face is red; after Save, a reopened window shows none red either.
  Repro: to find. In one window it cannot happen by the code's logic (red = known and pointing in; the suggestion flips exactly those), so the suspects are the steps between windows: the reload of saved flips (matched by face centre, within 5 mm) and the build's replay of them.
  H1: two faces within 5 mm (a doubled arch liner) share a saved point, so one of them is never flipped on reload or in the build. H2: the build changes the mesh (faces merged or reordered), so a saved point no longer lands on its face. H3: the 10:55 picture was before Apply (the selection shown, not yet flipped; T114's bug at 10:58).
  Probes 12-11 on a demo copy of the Fit as committed 12-08 (`Project_CarMesh3D\scratch\claudeRun_B001_probe.m`, `_probe2`, `_probe3`; logs `B001_probe*_log.txt`): **not reproduced.** The window reopened would show 0 red faces (850 saved flips, all matched, each to its own face); the built mesh has none pointing in at the wheel arches. H1 ruled out for the Fit (no face matched twice), though 414 of the 850 saved points have 2 to 11 faces within the 5 mm tolerance: the match is fragile, and works because the saved points are exact face centres. H2 ruled out: the build keeps the same 22,276 faces and corners (vertices move at most 2 mm). H3 cannot be checked from the files.
  Found instead (now W023): the built mesh has 126 faces pointing in, all at the rear lamps (x -1.0..0 m, z 0.6..1.2 m; 120 light, 4 body, 2 glass). 120 of them the window cannot judge (gray: on its mesh the shape rule cannot tell their side); 6 lamp faces the build turns back against the saved flips. V&V accepted the Fit with these (under its 3% allowance).
  Status: not reproduced; waiting on Sean: does he still see red wheel-arch faces after the suggested flips, and on which vehicle?
- (W009 is a finding, not yet a B-item)

## Parked / Someday
- W016 Named stages of label edits, set by the user (Sean, 12-10 14:06: "suggest option to label edit stages in the mesh, by the user. That would have really helped here"): the user names a stage of the labels ("review paint, 11-26"; "after the badge fix") and can later see, compare or return to it. Why: on 12-10 nobody could tell from the files whether the Fit's review paint (body 738, marker 20, badge trim 2) was dropped on purpose at the 12-08 16:48 save (Q130). Today there are only the painter's timestamped copies (`versions\`) and git.
- LargeData backup check: design in the claude.ai project's `claude/largeData_check.md`. The weekly check starts its own chat (it ran 11-30 10:16 to 11:58 beside the main one without Sean knowing): such sessions should name themselves and never edit code, git or a vehicle (proposed, not decided).
- Sandbox the MATLAB connector in a separate Windows account (Sean, 11-28 08:39), after the AnimateCar3D work.
- AnswerGUI: a button that fills in an answer's details from the chat (Sean, 11-30 11:51).
- The long history and older "Parked / Someday" list: the claude.ai project's `claude/work_queue.md`.

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none yet)

## Finished (newest first)
- 2026-12-11 ~~W021~~ Release zips without Claude's files (request REQ_DebugTools_W049, 01:16: the 12-10 alpha's zip put CarMesh3D's `CLAUDE.md`, `.claude\` and `Documents\Claude\` into AnimateCar3D's `Utilities\CarMesh3D_2026_12_10_alpha\`). `.gitattributes` with export-ignore on those three (DebugTools' text); committed `937caec` (a `git archive` of it: 1394 entries, no Claude files), merged by Sean as PR #5 (`9f1f062`), released as CarMesh3D_2026_12_11_alpha 02:27 (tag checked by fetch); receipt Done + Check, doorbell rung.
- 2026-12-11 ~~W020~~ Session marker 🥅 (was 🟩; Sean 00:41) in `CLAUDE.md` and `claude_app_project_instructions.md`; Kit's receipt (00:48): `session_markers.json` lists 🥅 for CarMesh3D, 🟩 free.
- 2026-12-10 ~~W019~~ Alpha release for AnimateCar3D (request REQ_AnimateCar3D_W003, 16:47). AnimateCar3D's contract check `fcn_AnimateCar3D_checkCarMesh3D` 79 of 79 against this repo (16:49; `Project_CarMesh3D\scratch\W019_contract_log.txt`); against the old CarMesh3D_2026_11_20 it passes 41 of 54. Sean released CarMesh3D_2026_12_10_alpha 17:09, a full release (D007: the installer asks for `releases/latest`, which skips pre-releases); tag on `63528b9`; receipt Done + Check, doorbell rung.
- 2026-12-10 ~~W018~~ Claude can tell which CarMesh3D windows are open (Sean 15:04; Q134 A, D006): `fcn_CarMesh3D_trackOpenWindows` + test; each shown window writes `Working\openWindows\<window>_<pid>_<time>.txt` and removes it on close; main reports and clears files left by a crash; `tools\zz_deploy_shell` stops while a listed window is alive. Tests PASS 16:09-16:30 from `shell_dev`. Deployed 16:35, merged PR #4.
- 2026-12-10 ~~W013~~ No needless rebuilds (Sean 12:49; Q126 A, D003): `checks\buildInputs_<ID>.mat` fingerprints each build's inputs; Build judged by them, Review by its answers' fingerprints; the painter and Turn Faces Outward skip saves that change nothing. Q132 A: hook `ActionTexts`. Tests PASS 14:28 (main 461 s). Left undone: Wire the lamps still judged by file time (now W022). Merged PR #4.
- 2026-12-10 ~~W014~~ Placeholder gates 3-6 pass when their step is done, "Yes (implied)" (Sean 12:49; Q127 A, D004). Merged PR #4.
- 2026-12-10 ~~W004~~ Deploy and push: `zz_deploy_shell(true)` 16:35 copied 15 files (11 changed, 4 new) from `shell_dev`, checked byte for byte; commits `1cdf716`, `896383c` on `claude/2026-12-10-buildFingerprint`; merged by Sean as PR #4 (`63528b9`) 17:08.
- 2026-12-10 ~~W015~~ The Fit ready for AnimateCar3D (Q128 A, D005): its 12-08 files committed `fa0184a`, merged by Sean 13:33 (PR #3, `5009274`). V&V: Approved by SNB10 12-08 16:50:05; all 6 answers' fingerprints match; dimensions 12 of 12; final mesh 190 of 16,385 told faces in (1.2%, under 3%).
- 2026-12-08 ~~W001~~ The painter's save question is in `scratch\shell_dev` (Q121 A: Sean's windows closed, 04:16). Old painter kept as `fcn_CarMesh3D_paintLabels.m.bak_0417`; copies checked byte for byte; revision-history entry added; `script_test_fcn_CarMesh3D_paintLabels_saveKeeps.m` added to `tools\zz_deploy_shell.m`. Tests from shell_dev: saveKeeps PASS (19 s), paintLabels PASS (313 s), no timers left. T115 posted 04:26.
- 2026-12-08 ~~W012~~ Commit `77fe095`'s wrong message (another repo's work-queue text) corrected in `d70d59b`'s message, Sean's text of 02:16; merged to `main` by Sean as PR #2 (`56b4286`).
- 2026-12-02 Project set up from Claude_BrennanStarterKit (core, matlab); moved from the Claude app to Claude Code (D002).
- 2026-11-30 Main window and children deployed and pushed: `3619e0c..dd3afd9` (11:54), `dd3afd9..c482cb0` (12:03: the Fit's badge faces, G44, the face-save test). Build runs in a second MATLAB with a progress box.
- 2026-11-30 AnswerGUI repo pushed by Sean (12:08).
