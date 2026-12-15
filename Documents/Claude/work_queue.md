# Work queue: CarMesh3D   (updated 2026-12-15 01:58)
Next IDs: Q140 · S001 · W024 · D008 · T117 · B002 · L001 · R001
<!-- Kit v0.9. Read at session start by the startup hook: it shows each card's title, Status, Next by, Next and Waits on, and the other sections down to "Item notes". Claude updates the ID ledger in the same edit that assigns an ID. Moved here 2026-12-02 from the chat session's queue when CarMesh3D moved to Claude Code; Q and T numbers continue from Q120 and T114b. Redrawn 2026-12-11 03:00 as the kit's priorities list; converted 2026-12-15 01:58 to cards (skill session-handoff, cards.md section 4): the old lines are kept under "Item notes". -->

## Goals
*Drafted by Claude 2026-12-15 01:58 from the open items; asked as Q139. The `(draft)` marks come off when Sean answers.*
- **G1 (draft) Sean, and later a student, can take a downloaded vehicle model to a finished, checked CarMesh3D vehicle through the main window, and every mark and step on the way tells the truth.** Done when: the end-to-end practice run (T110) and the Fit's end-to-end run on the real Fit pass with nothing Sean has to work around.
- **G2 (draft) Every saved vehicle mesh is right and stays right: faces point outward, glass and lamps cannot be mistaken for each other, and what the user wrote into an edit is kept.** Done when: the Fit's built mesh has no face the build turns back against the user's flips, odd glass has its own colour, and a save keeps the names the user wrote.
- **G3 (draft) The project's rules and way of working each live in one current place, so a new session or student can follow them.** Done when: the GUI lessons are in the GUI rules and naming table, the old notes files are gone, and the dev-folder pattern is decided and written in `CLAUDE.md`.

## Names
- **The Fit**: the Honda Fit in `Data/`, the first finished vehicle; the test and example vehicle.
- **Main window**: `fcn_CarMesh3D_main`, the window that walks a vehicle from download to approval.
- **Ladder**: the main window's list of steps and gates, each with a mark (green check, gray dot, out of date).
- **Gate**: a step where Sean answers Yes before the next steps count; "Yes (implied)" when its step is done (D004).
- **Painter**: `fcn_CarMesh3D_paintLabels`, the window where faces are painted with labels (glass, headlamp, trim).
- **Turn Faces Outward**: the window that finds faces pointing into the car and flips them; it saves each flip as a point.
- **Overlay lift**: `fcn_CarMesh3D_separateOverlays` moves faces that lie on another surface (a lamp lens on the body) 2 mm outward so both draw.
- **Odd glass**: faces labelled glass in a place glass does not belong; the Validate Import pictures draw it in a warning colour.
- **`shell_dev` and deploy**: Claude's copy of the main window's files in `Project_CarMesh3D\scratch\shell_dev`, copied into the repo by `tools\zz_deploy_shell` only when Sean's CarMesh3D windows are closed.
- **Answer queue**: the window where Sean answers Claude's questions and test steps (`zzPostItem`, `Project_CarMesh3D\answerQueue`).

## Priorities
*As of: 2026-12-15 01:58*

### #1 Sean has confirmed the main window's implied gates and marks on a copy of the Fit
*Built and merged in PR #4 (12-10) and in both alpha releases. Left: Sean runs the test step and judges what he sees.*
- **Status:** Now
- **Goal:** G1
- **What:** Sean opens the main window on a temporary copy of the Fit and judges how the ladder shows passed gates, implied gates ("Yes (implied)") and done steps.
- **Why:** a green check must mean a gate passed; before, a saved file alone showed green, and the Build, Name each lamp, Wire and Review rows misled.
- **How:** the T-step in the answer queue; Sean's MATLAB runs the new code only after `clear functions` or a restart.
- **Then:** on a pass, Claude closes this and, with Sean's answer to Q123, the ladder-marks card (#2); on a bug, Claude fixes it.
- **Next by:** Sean
- **Next:** Sean runs T116 from the answer queue.
- **Sean's part:** Light: one window run, about 10 min.
- **Duration:** Claude 10 min, Sean 10 min (estimate)
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T116

### #2 A green check on the main window's ladder always means a gate passed
*Built on Q123's default A (a done step shows a gray dot) while Sean was away, and merged in PR #4. Left: Sean's answer to Q123 and his run of T116.*
- **Status:** Now
- **Goal:** G1
- **What:** the ladder shows green only for a gate Sean passed; a step whose file is saved shows a gray dot; Help names both marks.
- **Why:** one green check for both "a file was saved" and "a gate passed" misled Sean in the 11-30 practice run.
- **How:** done in `fcn_CarMesh3D_main` (its marks and their style); if Sean picks B or C, Claude redoes it from the backup in `shell_dev`.
- **Then:** Claude closes it on Q123 A and a T116 pass, or reworks it on B or C.
- **Next by:** Sean
- **Next:** Sean answers Q123 (which marks the ladder shows).
- **Sean's part:** Light: one question and the T116 run, about 5 min beyond T116.
- **Duration:** Claude 0 to 60 min (60 only on B or C), Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W002

### #3 The GUI lessons and naming rules live in the GUI rules file and the naming table, and nothing points to the old notes
*Claude drafted the edits on 12-08. Left: Sean's OK (Q124), then Claude applies them.*
- **Status:** Now
- **Goal:** G3
- **What:** move the MATLAB and GUI lessons into section G of the GUI rules, naming rules C5 to C9 and E1 to E3 into the naming table, and fix rule G7's pointer to the old `claude/how_we_work.md`.
- **Why:** one fact, one home: the lessons sit in an old notes file that no session reads at start.
- **How:** apply `Project_CarMesh3D\scratch\W005_draft_edits.md`; design files are written only after Sean says DONE EDITING.
- **Then:** Claude runs `fcn_CarMesh3D_checkNames` and asks Sean to merge.
- **Next by:** Sean
- **Next:** Sean answers Q124 (apply the drafted edits now, or read them first).
- **Sean's part:** Light: one answer, or a read of the draft (about 15 min).
- **Duration:** Claude 30 min, Sean 5 to 15 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W005

### #4 Sean has chosen how Claude develops the main window: a dev folder plus deploy, or the `claude/` branch in the repo
*Today Claude builds in `shell_dev` and deploys with `zz_deploy_shell`. Left: Sean's choice, then the rule written down.*
- **Status:** Now
- **Goal:** G3
- **What:** keep `shell_dev` and the deploy step, or build directly on the `claude/` branch in the repo.
- **Why:** the dev folder keeps Sean's open MATLAB running the repo's files undisturbed, but adds a copy step (on 12-14 it listed 11 files as changed that differed only in line endings); the branch is simpler, but switching branches changes files under Sean's open windows.
- **How:** a question to Sean with both options; since W018, Claude can see which CarMesh3D windows are open.
- **Then:** Claude records the choice in `decisions.md` and in `CLAUDE.md`'s Commands.
- **Next by:** Sean
- **Next:** Sean chooses, once Claude has posted the question with a Q-ID (not yet numbered).
- **Sean's part:** Light: one answer, about 5 min.
- **Duration:** Claude 20 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W006

### #5 The "View" window opens the Labels viewer with photos off and the turning bar hidden
*Not built. `fcn_CarMesh3D_viewLabels` has no option yet for either, and which control "the turning bar" is was never written down.*
- **Status:** Blocked
- **Goal:** G1
- **What:** a "View" button that opens the Labels viewer with these defaults, with the same options and icons.
- **Why:** Sean asked for a quick look at a vehicle without the editing clutter (Q119, 11-30).
- **How:** add the two options to `fcn_CarMesh3D_viewLabels` and call it from the main window.
- **Then:** Claude builds and tests it; Sean judges it in a T-step.
- **Next by:** Sean
- **Next:** Sean says which control "the turning bar" is (the photo dial, or the turn-together rail button?).
- **Sean's part:** Light: one answer now, a short T-step later.
- **Duration:** Claude 2 h, Sean 2 min now and 10 min later
- **Can start:** when Sean names the control
- **Waits on:** Sean to say which control the "turning bar" is.
- **As of:** 2026-12-15 01:58
- **ID:** W003

### #6 Turn Faces Outward leaves no face red after the suggested flips
*Sean saw red wheel-arch faces after the flips (picture, 11-30 10:55; bug B001). Claude's probes on the Fit (12-11) did not reproduce it. Left: Sean says whether he still sees it, and on which vehicle.*
- **Status:** Now
- **Goal:** G2
- **What:** after "Select the suggested faces" and Apply, no face shows red, and none does after Save and reopening.
- **Why:** a red face left after the suggested fix means either a face still points in or the window misjudges it; either way Sean cannot trust the step.
- **How:** reproduce on Sean's vehicle; the suspects are the reload of saved flips (matched within 5 mm) and the build's replay of them (B001 under Bugs).
- **Then:** Claude fixes it with a test, or closes B001 if Sean no longer sees it.
- **Next by:** Sean
- **Next:** Sean says whether he still sees red wheel-arch faces after the suggested flips, and on which vehicle.
- **Sean's part:** Light: one answer, about 5 min.
- **Duration:** Claude 1 to 3 h if it reproduces, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W010

### #7 The build turns no face back against the user's saved flips
*The Fit's built mesh has 126 rear faces pointing in: 120 the window cannot judge (it shows them gray), and 6 lamp faces the build turns back because it replays the saved flips before the overlay lift. Left: Sean picks the fix (Q137), then Claude builds and tests it.*
- **Status:** Now
- **Goal:** G2
- **What:** each saved flip lands on its own face in the build, so the 6 lamp faces end up pointing out.
- **Why:** the user flipped those faces; the build silently undoing it makes the saved work untrustworthy, though V&V accepted the Fit (under its 3% allowance).
- **How:** per Q137: A match against the faces' lifted positions (recommended), B save pre-lift positions, C match on direction too.
- **Then:** Claude tests it on a copy of the Fit (0 of the 6 turned back) and asks Sean to merge.
- **Next by:** Sean
- **Next:** Sean answers Q137.
- **Sean's part:** Light: one answer, about 5 min.
- **Duration:** Claude 3 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W023

### #8 Glass in an odd place is drawn in a colour that cannot be mistaken for a lamp
*Today's orange is nearly the turn-signal colour; pure red is nearly the tail/brake colour. Claude made a comparison sheet (`Documents/Review_CarMesh3D_W007_OddGlassColour.md`). Left: Sean's pick (Q136), then a small code change.*
- **Status:** Now
- **Goal:** G2
- **What:** the Validate Import pictures draw odd glass in a colour, or colour plus outline, unlike any lamp label.
- **Why:** Sean asked for the brightest red (11-30), but tail and brake lamps are red too, so a reader could take odd glass for a lamp.
- **How:** change the colour in `fcn_CarMesh3D_assess_lampsAndGlass` (two lines) as Sean picks.
- **Then:** Claude tests it; Sean sees it in the next Validate Import.
- **Next by:** Sean
- **Next:** Sean answers Q136.
- **Sean's part:** Light: a look at the sheet and one answer, about 5 min.
- **Duration:** Claude 1 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W007

### #9 The painter keeps a name or note the user wrote into a paint edit
*On Save, the painter renames every paint edit "review: painted <label>", so the 11-30 note on the Honda badge was lost at the 12-08 save. Left: Sean picks how (Q138).*
- **Status:** Now
- **Goal:** G2
- **What:** a name the user wrote into a paint edit survives opening and saving in the painter.
- **Why:** the name was the only record of why faces were changed; losing it left nobody able to tell whether the change was on purpose (Q130).
- **How:** per Q138: A group faces on Save by label and loaded name (recommended), B a Note field, C leave as it is.
- **Then:** Claude builds and tests it; named stages of edits (W016, Someday) build on it.
- **Next by:** Sean
- **Next:** Sean answers Q138.
- **Sean's part:** Light: one answer, about 5 min.
- **Duration:** Claude 3 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W009

### #10 Two old notes files are in the Recycle Bin
*`Project_CarMesh3D\how_we_work.md` (11-22) is on `delete_ready.txt`; the tracked `Documents/work queue.md` (11-24) needs a `git rm`. Left: Sean's review and OK.*
- **Status:** Now
- **Goal:** G3
- **What:** both old files gone, so no session follows their out-of-date rules.
- **Why:** the project's rules and record now live in `CLAUDE.md` and `Documents/Claude/` (D002); old copies mislead.
- **How:** Sean runs the kit's script on `delete_ready.txt`; Claude does `git rm` of the tracked file on Sean's OK, in a commit he reviews.
- **Then:** Claude closes it.
- **Next by:** Sean
- **Next:** Sean reviews `delete_ready.txt` and says yes or no to `git rm` of `Documents/work queue.md`.
- **Sean's part:** Light: about 5 min.
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W011

### #11 Sean has decided whether the Fit's lost review paint goes back
*36 faces of review paint (badge trim, side markers, door-handle trim) were lost at the 12-08 save, pictured in `Documents/Review_CarMesh3D_Q130_FitReviewPaint.md`. Sean parked it on 12-10: the change is nearly invisible.*
- **Status:** Now
- **Goal:** G2
- **What:** put the old paint back on the Fit, or leave it.
- **Why:** the Fit is the example vehicle and went to AnimateCar3D as merged; its labels should be what Sean meant.
- **How:** reapply the 36 faces' old labels on a branch, then rerun V&V.
- **Then:** if after a release, the fix reaches AnimateCar3D as a change request.
- **Next by:** Sean
- **Next:** Sean decides, when he takes it up again (parked 12-10: "park this for a low priority follow up later").
- **Sean's part:** Light: one decision, about 5 min.
- **Duration:** Claude 1 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W017

### #12 The main window gains a layout picker, copy buttons, the checks after gate 2 and the lamp-functions changes
*A bundle of five requests from 11-30; none started. Left: Sean says which part comes first.*
- **Status:** Now
- **Goal:** G1
- **What:** a one-click layout picker (a default per phase); "Copy screen" and "Copy window" in the answer queue; a global turn switch if T113 wants it; the checks after gate 2; lamp-functions changes (notes, review-note pop-ups, the V&V core-lamp check).
- **Why:** each removes a step Sean does by hand in the practice run.
- **How:** one part at a time, each built in `shell_dev`, tested, and judged by Sean in a T-step.
- **Then:** each part gets its own T-step.
- **Next by:** Sean
- **Next:** Sean picks which of the five parts comes first.
- **Sean's part:** Heavy: a T-step per part, about 15 min each.
- **Duration:** Claude 1 to 2 days in all, Sean 1 to 2 h in all (estimate)
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W008

### #13 Sean has judged the painter's save question
*In `main` since PR #4. Left: Sean judges it.*
- **Status:** Now
- **Goal:** G1
- **What:** the painter's question on closing (Revert to start, Save): its wording, the order of the choices, the default.
- **Why:** a wrong default loses paint; that is how the 12-08 save went.
- **How:** the T-step in the answer queue.
- **Then:** Claude fixes what Sean finds, or closes it.
- **Next by:** Sean
- **Next:** Sean runs T115 from the answer queue.
- **Sean's part:** Light: about 5 min.
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T115

### #14 Faces saved in Turn Faces Outward carry into Build, and Build shows its progress box
*Posted 11-30 11:58, after the save-question fix. Left: Sean's run.*
- **Status:** Now
- **Goal:** G1
- **What:** save faces with the new question in Turn Faces Outward, then Build, and watch its progress box.
- **Why:** the 11-30 practice run stopped at Build (T110); this checks the fix end to end.
- **How:** the T-step in the answer queue.
- **Then:** on a pass, the practice run (#18) can continue past Build.
- **Next by:** Sean
- **Next:** Sean runs T114b from the answer queue.
- **Sean's part:** Heavy: a build run, about 20 min.
- **Duration:** Claude 10 min, Sean 20 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T114b

### #15 Sean has said whether the global "turn all together" switch is still wanted
*Turning viewers together was built per window. Left: Sean's judgement.*
- **Status:** Now
- **Goal:** G1
- **What:** try turning several viewers together and say whether one global switch is still wanted.
- **Why:** the answer decides one part of the layout bundle (#12).
- **How:** the T-step in the answer queue.
- **Then:** Claude adds or drops that part of #12.
- **Next by:** Sean
- **Next:** Sean runs T113 from the answer queue.
- **Sean's part:** Heavy: several windows open, about 15 min.
- **Duration:** Claude 5 min, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T113

### #16 Sean has said whether odd glass shown orange is a note or a stop
*Validate Import marks odd glass but goes on. Left: Sean's judgement.*
- **Status:** Now
- **Goal:** G2
- **What:** whether odd glass only marks the picture (a note) or stops the import until fixed (a stop).
- **Why:** odd glass is usually a labelling slip; a stop catches it, but slows every import.
- **How:** the T-step in the answer queue; its colour is #8's question.
- **Then:** Claude builds the stop if Sean wants it.
- **Next by:** Sean
- **Next:** Sean runs T112 from the answer queue.
- **Sean's part:** Heavy: an import run, about 15 min.
- **Duration:** Claude 5 min to 1 h, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T112

### #17 Sean has judged the windows' arrangement, round 2
*Built after round 1's comments. Left: Sean's judgement.*
- **Status:** Now
- **Goal:** G1
- **What:** Arrange places windows edge to edge; one of each viewer but Labels; the thin headlamp icon; photos Off and On.
- **Why:** the windows must not cover each other during a vehicle's steps.
- **How:** the T-step in the answer queue.
- **Then:** Claude fixes what Sean finds.
- **Next by:** Sean
- **Next:** Sean runs T111 from the answer queue.
- **Sean's part:** Heavy: several windows, about 15 min.
- **Duration:** Claude 10 min, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T111

### #18 The end-to-end practice run passes
*It stopped at Build on 11-30 (fixed since; #14 checks that). The Turn Faces Outward drag fix (11-29) is not yet confirmed.*
- **Status:** Now
- **Goal:** G1
- **What:** a whole vehicle taken through the main window, from import to approval, on a practice copy.
- **Why:** it is how G1 is shown to be met.
- **How:** the T-step in the answer queue; afterwards, the same on the real Fit.
- **Then:** the Fit's end-to-end run on the real Fit.
- **Next by:** Sean
- **Next:** Sean runs T110 from the answer queue, after T114b passes.
- **Sean's part:** Heavy: about 1 h.
- **Duration:** Claude 30 min, Sean 1 h
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** T110

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Details or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Full text of every open Q and T: the answer queue (`Project_CarMesh3D\answerQueue\openItems.json`; snapshot `Project_CarMesh3D\Documents\Claude\open_items_snapshot_2026_12_02.json`). None is changed, closed or renumbered without Sean's permission (Sean, 12-02 01:41).*
- Q139 (12-15 01:58, the card conversion, asked in the chat): are the three draft goals G1 to G3 at the top of this file right? A yes, take off the (draft) marks (recommended); B Sean rewrites them; C Claude redrafts after Sean's notes.
- Q123 (12-08 04:44, W002): which marks the main window's ladder shows, so a green check always means a gate passed? A green only for a gate's Yes, a done action a gray dot (recommended); B no action marks; C an action's check green only once its gate passed. Sheet: `Project_CarMesh3D\scratch\Q123_ladderMarks_sheet.html`. Default A built while Sean was away and now in `main` (still open: his answer stands).
- Q124 (12-08 04:44, W005): may Claude apply the drafted edits (`Project_CarMesh3D\scratch\W005_draft_edits.md`) to the GUI rules file and the naming table? A yes, apply now (recommended); B Sean reads the draft first; C keep the table's C8, add the agreed C8 as C10.
- Q125 (12-08 17:00, asked in the chat): `answerQueue\answers.jsonl` has no answer after 2026-11-30 11:00, though T110-T115, Q120, Q123 and Q124 are open in `openItems.json`. Is the window open and writing to that folder? **Answered A (12-08 17:0x).** Result (12-09 01:00): the screenshot could not show MATLAB's windows (they belong to `matlab.exe`, which is not the granted "MATLAB R2025b"); Sean declined access to `matlab.exe`. Still unknown whether the window is open: Sean to check. (Since W018, a window opened after the 12-10 merge lists itself in `Working\openWindows`.)
- Q136 (12-11 03:0x, W007): how should glass in an odd place be drawn in the Validate Import pictures? A pure red outlined in black (recommended: set apart from a red tail lamp by its outline, not by colour alone); B pure red (9.6 ΔE from the tail/brake label); C keep today's orange (6.7 ΔE from the turn-signal label). Sheet: `Documents/Review_CarMesh3D_W007_OddGlassColour.md`. In the answer queue.
- Q137 (12-14 18:28, W023, asked in the chat): how should the build match a saved face flip to its face, now that overlay faces are lifted 2 mm after the flips are replayed? A the build finds each flip's face by matching against the faces' lifted positions (a trial lift), then flips those faces before the real lift (recommended: the saved points are the lifted face centres, so the match is exact; saved files unchanged; to be proved by a test on the Fit); B the window saves each flip at the face's position before the lift (changes what is saved; old saves need converting); C match on the saved direction too (weak: an overlay faces the same way as the surface under it). These replace W023's earlier A/B/C (C there, replay after the lift, is known not to fix the 6).
- Q138 (12-14 18:28, W009, asked in the chat): how should the painter keep a name written into a paint edit? A on Save, group faces by label and by the name they were loaded with, so a named edit keeps its name (recommended); B a Note field the painter shows and keeps; C leave as it is (names rewritten on Save).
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

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none yet)

## Item notes
*Longer records by ID. The 2026-12-11 priorities list, its Now and Blocked sections, and the Details are kept here as they were written at the conversion to cards (2026-12-15 01:58); only `- [ ] ` became `- `.*
### Old priorities list (2026-12-11 03:00)
High:
- T116 (Sean light) The main window's implied gates and marks, on a temporary copy of the Fit (W002, W013, W014; in `main` since PR #4).
- W002 (Sean light) The ladder's marks: built and merged on Q123's default A; waits on Q123 and T116.
Medium:
- W005 (Sean light) GUI lessons into the GUI rules and naming table; waits on Q124.
- W006 (Sean light) The dev-folder pattern: `shell_dev` + deploy, or the `claude/` branch in the repo; a Q to Sean.
- W003 (Blocked: Sean to say which control the "turning bar" is) The "View" window.
Low:
- W010 (Sean light) Turn Faces Outward: wheel-arch faces stay red after the suggested flips (B001): not reproduced on the Fit 12-11; does Sean still see it, on which vehicle?
- W023 (Sean light) The Fit's built mesh: 126 rear faces point in, which the window cannot show; cause of 6 found (flips replayed before the overlay lift); fix A/B/C for Sean.
- W007 (Sean light) Odd glass in a red that cannot be mistaken for a lamp: comparison sheet made; waits on Q136.
- W009 (Sean light) The painter rewrites paint-edit names, so a note in a name is lost: cause found; options A/B/C for Sean.
- W011 (Sean light) Two old notes files to the Recycle Bin: `how_we_work.md` is on `delete_ready.txt` (Sean's one review); the tracked `Documents/work queue.md` waits on Sean's OK for a `git rm`.
- W017 (Sean light) The Fit's review paint lost at the 12-08 save: put back or not (parked by Sean 12-10).
- W008 (Sean heavy) Layout picker, AnswerGUI copy buttons, global turn switch, checks after gate 2, lamp-functions changes.
- T115 (Sean light) The painter's save question. T114b, T113, T112, T111, T110 (Sean heavy): see "Tests to run".
Someday:
- W016 (Sean heavy) Named stages of label edits, set by the user.

### Old "Now" section
- (2026-12-11 02:53, Sean away: "run all W items that would not require Sean's input") the Unattended items above, one at a time.

### Old "Blocked" section
- Every copy into `shell_dev` or deploy into the repo: Sean's CarMesh3D windows must be closed first. Since W018 (merged 12-10 17:08), windows opened after Sean's MATLAB loaded that code list themselves in `Working\openWindows`; windows opened before do not.

### Details (format then: `W### [P1|P2|P3] Title — done when: … — links: Q/D/B IDs`)
- W002 [P1] Rework the main window ladder's marks — done when: a green check means the gate passed, not only that a file exists (Build, Name each lamp, Wire, Review rows confuse; T110 picture, 11-30 08:20). Cause found 12-08: in `fcn_CarMesh3D_main` the action mark (`fcn_INTERNAL_marks`, a file saved) uses the same green check as a passed gate (`fcn_INTERNAL_markStyle`). Built 12-08 04:48 on Q123's default A (Sean away): a done action is a gray dot; Help names both marks. Deployed with W013/W014 and merged (PR #4, `63528b9`, 12-10 17:08). If Sean picks B or C, redo from `shell_dev\fcn_CarMesh3D_main.m.bak_0448`; on A, T116 shows it.
- W022 [P2] "Wire the lamps" judged by fingerprints (W013's "Not changed": lamp functions older than the labels by file time = out of date; the Fit shows it, 16:48:45 vs 16:48:53, though nothing changed) — done when: the lamp-functions row is out of date only when the labels the lamp functions were made from have changed (D003), tested from `shell_dev`; deploy waits on Sean's windows closed (W018's list) and his merge. **Built 12-11 02:5x in `shell_dev`** (backups `.bak_0310` of main, its test and the design file): the row is out of date only when `fcn_CarMesh3D_lampFunctions` finds units the file does not name (Added) or names the labels no longer give (Dropped); the status names them; worked out once per state of the labels, raw mesh and lamp-functions files; the file times decide only if the units cannot be found. Probe: the Fit's file names all 19 units (0.6 s per check, cached). Test cases added: the Fit counts as current; labels saved again keep it current; a file naming a made-up lamp is out of date and names both lamps; the file put back is current. `script_test_fcn_CarMesh3D_main` PASS 03:08 (678 s) from `shell_dev`, no timers left (log `Project_CarMesh3D\scratch\W022_tests_log.txt`). Design note in `shell_dev\docs` (section 6). Left: deploy, commit, merge. **Deployed 2026-12-14 09:49** (Sean 09:48: "Yes, deploy W022"): only W022's three files (main, its test, the main design file), by `scratch\claudeRun_W022_deploy.m`: no open window listed; each repo file checked to be the one the backups were taken from; copies checked byte for byte; backups `Project_CarMesh3D\backups\W022_20261214_094927`. The other 11 files `zz_deploy_shell`'s dry run called "changed" differed only in line endings (git's checkout writes CRLF; `shell_dev` keeps LF): its compare now ignores them.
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

## Someday
*Kept as a list, not cards (cards.md section 4, step 3). W016 is the only W-item here.*
- W016 Named stages of label edits, set by the user (Sean, 12-10 14:06: "suggest option to label edit stages in the mesh, by the user. That would have really helped here"): the user names a stage of the labels ("review paint, 11-26"; "after the badge fix") and can later see, compare or return to it. Why: on 12-10 nobody could tell from the files whether the Fit's review paint (body 738, marker 20, badge trim 2) was dropped on purpose at the 12-08 16:48 save (Q130). Today there are only the painter's timestamped copies (`versions\`) and git.
- LargeData backup check: design in the claude.ai project's `claude/largeData_check.md`. The weekly check starts its own chat (it ran 11-30 10:16 to 11:58 beside the main one without Sean knowing): such sessions should name themselves and never edit code, git or a vehicle (proposed, not decided).
- Sandbox the MATLAB connector in a separate Windows account (Sean, 11-28 08:39), after the AnimateCar3D work.
- AnswerGUI: a button that fills in an answer's details from the chat (Sean, 11-30 11:51).
- The long history and older "Parked / Someday" list: the claude.ai project's `claude/work_queue.md`.

## Finished (newest first)
- 2026-12-14 ~~W022~~ "Wire the lamps" judged by the lamp units its file names, not file times (W013's leftover, D003): built 12-11 in `shell_dev`, test PASS there (678 s); deployed 12-14 09:49 on Sean's "Yes, deploy W022" (09:48), only its three files, checked byte for byte; `script_test_fcn_CarMesh3D_main` PASS against the repo 09:57 (445 s, `which` = repo, no timers left; log `Project_CarMesh3D\scratch\W022_repoTest_log.txt`). Committed on `claude/2026-12-11-session`; merge waits on Sean.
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
