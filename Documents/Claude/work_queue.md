# Work queue: CarMesh3D   (updated 2026-12-17 06:35)
Next IDs: Q181 · S001 · W035 · D044 · T118 · B003 · L004 · R001
<!-- Kit v0.9. Read at session start by the startup hook: it shows each card's title, Status, Next by, Next and Waits on, and the other sections down to "Item notes". Claude updates the ID ledger in the same edit that assigns an ID. Moved here 2026-12-02 from the chat session's queue when CarMesh3D moved to Claude Code; Q and T numbers continue from Q120 and T114b. Redrawn 2026-12-11 03:00 as the kit's priorities list; converted 2026-12-15 01:58 to cards (skill session-handoff, cards.md section 4): the old lines are kept under "Item notes". -->

## Goals
*Drafted by Claude 2026-12-15 01:58 from the open items; Sean kept them as written (Q139 A, 02:03; D008).*
- **G1 Sean, and later a student, can take a downloaded vehicle model to a finished, checked CarMesh3D vehicle through the main window, and every mark and step on the way tells the truth.** Done when: the end-to-end practice run (T110) and the Fit's end-to-end run on the real Fit pass with nothing Sean has to work around.
- **G2 Every saved vehicle mesh is right and stays right: faces point outward, glass and lamps cannot be mistaken for each other, and what the user wrote into an edit is kept.** Done when: the Fit's built mesh has no face the build turns back against the user's flips, odd glass has its own colour, and a save keeps the names the user wrote.
- **G3 The project's rules and way of working each live in one current place, so a new session or student can follow them.** Done when: the GUI lessons are in the GUI rules and naming table, the old notes files are gone, and the dev-folder pattern is decided and written in `CLAUDE.md`.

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
*As of: 2026-12-27 02:47 (card #17 added). Testing is now one panel at a time with working examples (D009, Q142 A): no T-steps through the main window; the main window is tested only for its gating.*

### #1 The Fit's "Are lamps and glass labeled?" answer is kept while its labels are unchanged
*The gate was right: label edits saved after Sean's 12-08 Yes turned 4 faces glass. Sean: put them back (Q141 A, D010).*
- **Status:** Now
- **Goal:** G2
- **What:** the 2 nose faces back to trim and the 2 headlamp faces back to light, in the Fit's working copy; then Sean looks and answers gate 1 again.
- **Why:** the 4 faces are a slip (D010) and are the gate's 4 "odd glass" faces.
- **How:** find how label edits are stored, change the 4 faces on a demo copy first and check (odd glass 0, fingerprint as at Sean's Yes), then the same in the working copy, which Sean commits from the main window.
- **Found (12-17 02:12, `Project_CarMesh3D\scratch\claudeRun_W025_probe.m`, `_probe2.m`; logs `W025_probe_log.txt`, `W025_probe2_log.txt`):** the saved fingerprint matches today's mesh with the label edits from before git `5009274`. Timeline 12-08: gate Yes 16:19; commit 16:30 (no label edits); face directions Yes 16:42; V&V approved 16:50; commit 16:51 with new label edits (4 faces to glass: 2 trim at x 3.356 m z 0.571 m, 2 headlamp at x 2.903 m y ±0.618 m z 0.723 m; 14 body to trim). No "label edits saved" line in the mesh history for that save.
- **Done in the working copy (12-17 02:55):** edit 13 ("review: painted glass (2 faces)", the 2 headlamp faces) replaced by an edit making the 2 nose faces trim (the nose faces' old trim edit was dropped by the 12-08 save; W017's lost paint). Tested first on demo copies (`claudeRun_W025_fixDemo2.m`; log `W025_fixDemo2_log.txt`): 4 faces as at the Yes, 0 other faces changed, odd glass 0. Applied by `claudeRun_W025_applyWorking.m` (guards: no window open, working edits equal the committed 13; backup `Project_CarMesh3D\scratch\W025_backup`; a mesh-history line added): gate 1 passes on the working copy and its fingerprint equals the one saved with Sean's Yes, so the Yes counts again.
- **Then:** the Mark-lamps-and-glass walk (#2) starts from the fixed labels.
- **Next by:** Sean
- **Next:** Sean opens the Fit in the main window (choose Resume), checks gate 1 reads "you answered Yes", rebuilds if asked, and saves to the library; Claude then commits the Fit's files on the `claude/` branch.
- **Sean's part:** Light: about 10 min, plus a build.
- **Duration:** Claude 15 min
- **Can start:** now
- **As of:** 2026-12-17 02:55
- **ID:** W025

### #2 "Mark lamps and glass" works as intended standalone, used as a real job
*The first panel walk under D009 (Q143 A).*
- **Status:** Now
- **Goal:** G1
- **What:** Sean opens the panel alone on a demo copy of the Fit with one command and uses it for a real job; Claude's code tests check its details without the main window.
- **Why:** each panel must work standalone; the main window is then tested only for gating (D009).
- **How:** Claude first runs the panel's own test script and reads what it covers; then one short working-example item for Sean. The odd-glass colour (W007) is judged here.
- **Then:** the next panel in ladder order: Turn faces outward.
- **Next by:** Claude
- **Next:** set aside by Sean 12-27 15:30 (D033): the walk waits until the process structure (card #17, W029) gives the decision clarity it depends on, and comes back as a new T-step when the painter is switched over (P5). T117 as posted is not rerun. Its first two runs (12-17 03:23, 03:24) stopped on B002, whose fix was deployed 12-17 05:41 and has passed only hidden tests: the visible-window check is still owed.
- **Waits on:** W029 (card #17), phase P5.
- **Sean's part:** Light: one panel, about 15 min.
- **Duration:** Claude 1 h, Sean 15 min
- **Can start:** now
- **As of:** 2026-12-17 02:55
- **ID:** W026

### #3 A green check on the main window's ladder always means a gate passed
*Q123 closed as stale (Q142 A); its default A (a done step shows a gray dot) is in `main`. Sean answered Q140 A (D011): a gate that has not passed holds everything below it.*
- **Status:** Now
- **Goal:** G1
- **What:** while a gate has not passed (unanswered, out of date or failed), the implied gates below show gray "not checked", and the top bar and "n of 6 checks passed" count only down to it; an out-of-date gate is not drawn as plain "check next".
- **Why:** Sean read the ladder top to bottom in T110's note (12-17 1:59 AM): red at the top should hold everything below; the Fit showed green under a stale gate, and V&V was approved while gate 1 was stale.
- **How:** in `fcn_CarMesh3D_main` (implied gates, about line 660; "check next", about line 750), with a code test of the gate logic over file states (D009: gating is what the main window is tested for).
- **Then:** Sean checks the transitions once, on a demo copy.
- **Next by:** Claude
- **Next:** Claude builds it with the code test.
- **Duration:** Claude 2 h
- **Can start:** now
- **As of:** 2026-12-17 02:50
- **ID:** W002

### #4 The GUI lessons and naming rules live in the GUI rules file and the naming table, and nothing points to the old notes
*Claude drafted the edits on 12-08. Sean's OK: Q124 closed with its default A applied (Q142 A, D009).*
- **Status:** Now
- **Goal:** G3
- **What:** move the MATLAB and GUI lessons into section G of the GUI rules, naming rules C5 to C9 and E1 to E3 into the naming table, and fix rule G7's pointer to the old `claude/how_we_work.md`.
- **Why:** one fact, one home: the lessons sit in an old notes file that no session reads at start.
- **How:** apply `Project_CarMesh3D\scratch\W005_draft_edits.md`; design files are written only after Sean says DONE EDITING.
- **Then:** Claude runs `fcn_CarMesh3D_checkNames` and asks Sean to merge.
- **Next by:** Claude
- **Next:** Claude applies the drafted edits (records only), when Sean is away.
- **Duration:** Claude 30 min
- **Can start:** now
- **As of:** 2026-12-17 02:50
- **ID:** W005

### #5 Sean has chosen how Claude develops the main window: a dev folder plus deploy, or the `claude/` branch in the repo
*Today Claude builds in `shell_dev` and deploys with `zz_deploy_shell`. Left: Sean's choice, then the rule written down.*
- **Status:** Now
- **Goal:** G3
- **What:** keep `shell_dev` and the deploy step, or build directly on the `claude/` branch in the repo.
- **Why:** the dev folder keeps Sean's open MATLAB running the repo's files undisturbed, but adds a copy step (on 12-14 it listed 11 files as changed that differed only in line endings); the branch is simpler, but switching branches changes files under Sean's open windows.
- **How:** a question to Sean with both options; since W018, Claude can see which CarMesh3D windows are open.
- **Then:** Claude records the choice in `decisions.md` and in `CLAUDE.md`'s Commands.
- **Next by:** Claude
- **Next:** Sean chose the `claude/` branch in the repo (Q168 A, D031, 12-27); `CLAUDE.md` says so. Left: Claude checks that `scratch\shell_dev` holds nothing the repo lacks, then the dev folder and `zz_deploy_shell` are retired.
- **Sean's part:** Light: one answer, about 5 min.
- **Duration:** Claude 20 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W006

### #6 The "View" window opens the Labels viewer with photos off and the turning bar hidden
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

### #7 Turn Faces Outward leaves no face red after the suggested flips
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

### #8 The build turns no face back against the user's saved flips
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

### #9 Glass in an odd place is drawn in a colour that cannot be mistaken for a lamp
*Today's orange is nearly the turn-signal colour; pure red is nearly the tail/brake colour. Claude made a comparison sheet (`Documents/Review_CarMesh3D_W007_OddGlassColour.md`). Q136 closed as stale (Q142 A): the colour is judged in the Mark-lamps-and-glass walk (#2).*
- **Status:** Now
- **Goal:** G2
- **What:** the Validate Import pictures draw odd glass in a colour, or colour plus outline, unlike any lamp label.
- **Why:** Sean asked for the brightest red (11-30), but tail and brake lamps are red too, so a reader could take odd glass for a lamp.
- **How:** change the colour in `fcn_CarMesh3D_assess_lampsAndGlass` (two lines) as Sean picks.
- **Then:** Claude tests it; Sean sees it in the next Validate Import.
- **Next by:** Sean
- **Next:** Sean judges the odd-glass colour during the Mark-lamps-and-glass walk (#2).
- **Sean's part:** Light: part of the walk.
- **Duration:** Claude 1 h
- **Can start:** with #2
- **Waits on:** #2 (W026).
- **As of:** 2026-12-17 02:50
- **ID:** W007

### #10 The painter keeps a name or note the user wrote into a paint edit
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

### #11 Two old notes files are in the Recycle Bin
*`Project_CarMesh3D\how_we_work.md` (11-22) is on `delete_ready.txt`; the tracked `Documents/work queue.md` (11-24) needs a `git rm`. Left: Sean's review and OK.*
- **Status:** Now
- **Goal:** G3
- **What:** both old files gone, so no session follows their out-of-date rules.
- **Why:** the project's rules and record now live in `CLAUDE.md` and `Documents/Claude/` (D002); old copies mislead.
- **How:** Sean runs the kit's script on `delete_ready.txt`; Claude does `git rm` of the tracked file on Sean's OK, in a commit he reviews.
- **Then:** Claude closes it.
- **Next by:** Sean
- **Next:** `Documents/work queue.md` was removed from git on 12-27 15:32 (Q171 A, D035), in a commit on the `claude/` branch. Left: Sean runs the kit's script on `delete_ready.txt`, which holds `how_we_work.md`; Claude needs the kit's folder path once to give the full command.
- **Sean's part:** Light: about 5 min.
- **Duration:** Claude 10 min, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W011

### #12 Sean has decided whether the Fit's lost review paint goes back
*36 faces of review paint (badge trim, side markers, door-handle trim) were lost at the 12-08 save, pictured in `Documents/Review_CarMesh3D_Q130_FitReviewPaint.md`. Sean parked it on 12-10: the change is nearly invisible.*
- **Status:** Now
- **Goal:** G2
- **What:** put the old paint back on the Fit, or leave it.
- **Why:** the Fit is the example vehicle and went to AnimateCar3D as merged; its labels should be what Sean meant.
- **How:** reapply the 36 faces' old labels on a branch, then rerun V&V.
- **Then:** if after a release, the fix reaches AnimateCar3D as a change request.
- **Next by:** Sean
- **Next:** closed 12-27 15:36 (Q174 A, D038): the paint is not put back. Claude moves this card to Finished at the next handoff.
- **Sean's part:** Light: one decision, about 5 min.
- **Duration:** Claude 1 h, Sean 5 min
- **Can start:** now
- **As of:** 2026-12-15 01:58
- **ID:** W017

### #13 The main window gains a layout picker, copy buttons, the checks after gate 2 and the lamp-functions changes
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

### #14 The approved-folders list names every folder the rules send Claude to
*Found by the G5-P3 first-start check B4, 2026-12-17 01:44.*
- **Status:** Now
- **Goal:** G3
- **What:** `CLAUDE.local.md`'s approved list leaves out folders the rules send Claude to: the shared requests folder `C:\Users\snb10\Desktop\Claude\Requests` (skill change-requests, CLAUDE.md "Related repos"), the kit folder `C:\Users\snb10\Desktop\Claude\Project_Kit` (session_markers.json, read only) and `C:\Users\snb10\.claude` (settings.json and settings_explained.json, read only).
- **Why:** skill folder-access allows only listed folders; a rule that needs an unlisted one cannot be followed safely.
- **How:** Sean adds the lines he approves (only the user adds to this list); Claude does not use these folders until then.
- **Next by:** Sean
- **Next:** done 12-27 15:31 (Q170 A and C, D034): the Requests folder and `C:\Users\snb10\.claude` (read only) are on the list; `Project_Kit` was not approved, so the global rule that points into it cannot be followed from this repo. Claude moves this card to Finished at the next handoff.
- **Duration:** Sean 2 min
- **Can start:** now
- **As of:** 2026-12-17 01:44
- **ID:** W024

### #15 A label edit can never pick every face by accident
*Found in W025 (12-17): taking the only 2 points out of an edit left it with no filter, and `fcn_CarMesh3D_editLabels` then applied it to every face (the whole Fit turned glass, on a demo copy only).*
- **Status:** Now
- **Goal:** G2
- **What:** an edit with no picking filter left (empty Points, FaceIndices, Region, Material, Group, CurrentPart) picks no face, or is refused with a clear error; the painter never saves one.
- **Why:** one emptied edit silently relabels the whole mesh.
- **How:** a guard in `fcn_CarMesh3D_editLabels` with a test case; check whether the painter can save an edit with its points removed.
- **Next by:** Claude
- **Next:** Claude writes the failing test, then the guard.
- **Duration:** Claude 1 h
- **Can start:** now
- **As of:** 2026-12-17 02:55
- **ID:** W027

### #16 The mesh with saved label edits does not depend on file times
*Found in W025 (12-17): `fcn_CarMesh3D_meshWithLabelEdits` uses the stage-1 cache plus the edits only when the edits file is newer than the mesh file; a git checkout can write both in the same second (the Fit's are both 12-10 13:32:58), and then the mesh file wins. For the Fit today both give the same labels (probe3).*
- **Status:** Now
- **Goal:** G2
- **What:** the choice uses a fingerprint of the edits (as D003 does for builds), not file times.
- **Why:** the global rule (fingerprint the data, not the file) and D003; a checkout order must never change which labels a gate sees.
- **How:** compare the edits' fingerprint with the one the build recorded (`checks\buildInputs_<ID>.mat`, D003).
- **Next by:** Claude
- **Next:** Claude checks what the build record holds, then proposes the change.
- **Duration:** Claude 2 h
- **Can start:** now
- **As of:** 2026-12-17 02:55
- **ID:** W028

### #17 A vehicle's process state can be asked, tested and debugged with no window open
*Sean asked (12-25) for a structure that takes state-flow debugging out of the GUI; the design is `Documents/Documentation_CarMesh3D_processStructure.md` (D012, D013). Sean said GO on its first phase, P0, on 12-27 02:32; P0's reading and tables are done and wait on Sean's reading. Rank proposed by Claude as last; Sean re-ranks.*
- **Status:** Waiting
- **Goal:** G1
- **What:** five layers (vehicle record, mesh products, process state, actions, windows), built as new functions and tests first (phases P0 to P4), with every test case read from one table of allowed transitions; the windows are switched over only afterwards (P5), with Sean.
- **Why:** 8 of 10 open problems sit below the window layer, and the only way to ask about a gate today is to build the main window (its test takes 445 to 678 s).
- **How:** the design file's plan (section 13) and its agent rules (sections 11.4 to 11.9); a script check and a fresh reviewing agent guard twelve constraints (section 3.1).
- **Then:** the open cards on gates, file times and label edits (#3, #15, #16) are built inside this structure, not separately.
- **Next by:** Claude
- **Next:** P4 IS BUILT AND STOPPED BEFORE P5 (12-28 18:54, commit 6ac323e): 20 action and record functions, tables `2026-12-28d` with rows TR19 to TR24, an end-to-end walk test; the lead's runs: 43 tests PASS, layer check 0 findings, net 1 0 mismatches of 82,987, the walk PASS (5270 s). Next is Sean's: read the "before P5" list under "Waiting on the user" (Q180 first), then say GO on P5. The earlier state, kept for the record: P3 is running (Sean's GO, D040, 12-27 15:48: unattended, on the defaults, in parallel; stop before P5). Wave 1 started about 15:50: `processSteps` and `processGather`, one builder agent each. Wave 2 after it: classify, decide and allowed; report and health; net 1's test. Then P4. The plan is in `handoff.md`'s 15:51 lines. Earlier state, kept for the record: Sean was to say GO on P3 (D017 stopped before it). On 12-27 between 13:27 and 13:57 Sean answered every point that blocked P3 (D018 to D027: CG1, CG3, CG10, CG11, CG20, CG21, Q153, TR02, DF16); the design file carries them (rule R9, rows TR02 and TR16) and the fingerprint memo is removed (10 PASS, 14:20). The work owed before P3 is done (15:01): the 61 cases run again with no new difference; `fcn_CarMesh3D_meshLabelFingerprints`, `fcn_CarMesh3D_recordFiles` and `fcn_CarMesh3D_recordRestedOn` built, reviewed (eight conditions, applied) and tested (13 PASS); CG2, CG4, CG17 to CG19 closed by the lead's rulings; row TR16 in the catalogue. For P3's brief, open in the design file's 11.9: CG26 (the covers go by face order), CG28 (a large raw mesh lives in the model folder), CG29 (Readable is shallow for meshes). DF18 was not read out to Sean.
- **Sean's part:** Light: about 30 to 45 min for the two tables now; later one short T-step per window in P5.
- **Duration:** Claude 50 to 85 h over P0b to P6 (a guess, 12-27; to be given again from measured rates after the first five cases), Sean 2.5 to 4 h
- **Can start:** now
- **Waits on:** nothing until P5. Not decided, and now the lead's to settle on the design's principles (D040): what each step does when the library changed under a working copy (warn or refuse, D024); what a library folder viewed with no working copy shows (D020); the wording of gate 1's question (D026).
- **As of:** 2026-12-28 18:54 (P4 committed, 6ac323e; see `handoff.md`'s 18:54 lines). Before that: 2026-12-28 01:12 (P3 committed, 82e0461: 27 PASS by the lead's run; net 1's third run and the speed of classify, decide and allowed are open; see `handoff.md`'s 01:12 lines)
- **W-items:**
  - W029 (Sean, light): the build-out itself, by the design file's phases. P0 done 12-27 (stage-1 flips point settled; 43 scripts compared; 47 folders surveyed; transitions table completed; contract written; coverage tool verified). P0b started 12-27 03:00 (Sean's GO): 27 cases made through the hidden main window on demo copies of the Fit (logs `Project_CarMesh3D\scratch\P0b_slice.log`, `P0b_slice2.log`); DF15 to DF17 found (design file, section 6.10). Painter cases made 03:18 (Q155 A; `P0b_slice3.log`): 33 cases in all; W027 reproduced; DF18 found. Next: a case-builder agent (started 03:21) writes the catalogue and the case-pressing function as four files in `Functions/`; then a reviewing agent checks them against the constraints. Added to P0b by Sean (12-27 04:12, "Yes, please do that"): (1) each shared starting state is made once and copied for the cases that need it, so setups and builds are not repeated; (2) one case is run under the profiler to see where the window-opening time goes. Both stay inside the case builder's own files; they start after the agent's handoff. **P0b done 12-27 10:01** (commit fa68f9c, pushed): the catalogue (74 cases, 61 pressable) and the press function, four files in `Functions/`; reviewed twice by fresh agents (fail on nine findings, then pass with eight conditions, applied); tests 3 PASS, 173 s, run by the lead. Against the intended tables no case agrees outright; 25 of 61 differ only by W002 and the missing journal line. Saved starting states cut 45 cases from 2100 s to 1160 s. Left open, in the design file's section 6.10: three changes read but never run; the 61 cases owed one more run; row ON08 read two ways. P1 started 10:02 with the layer check. **P1 done 12-27 11:05** (commits 3e13132, a697a84): `fcn_CarMesh3D_checkLayers` (55 planted cases; 0 findings on the repo) and six record functions `fcn_CarMesh3D_record*`, each reviewed by a fresh agent (pass with conditions, applied). **P2 done 12-27 11:48:** `fcn_CarMesh3D_meshForm`, reviewed (pass with five conditions, applied); the lead's run of all ten new test scripts: 10 PASS, 78 s. Stopped before P3 (D017). Found: the library's stage-1 cache is from before the Fit's flips, because a commit skips `cache\` (design file F3, CG21); with no build record, which is every folder today, the new function would hide a new label edit until a build (CG20). Contract gaps CG1 to CG25 are in the design file's section 11.9, each with the phase it must be closed before.
  - W030 (Claude, waiting): the header of `fcn_CarMesh3D_faceDirectionsMesh` says its mesh is from before the fit and has no flips applied; both are out of date (design file, F3). Resumes when: the file is no longer frozen (after P4).
  - W031, state 12-27 16:12 (D036): the TransitConnect's regenerated script is written and proved on a demo copy, NOT applied: `Project_CarMesh3D\scratch\AG5\script_CarMesh3D_vehicle_2014_Ford_TransitConnect_XLTCargoLWB.m`, proof in `scratch\AG5\AG5_proof.log`. Four hidden builds (about 270 s each): new script with no flips gives the old script's mesh (34 of 35 fields equal, only the build date differs); with three test flips exactly those three faces turn (and 40 interior labels move, not traced); the old script ignores the same flips. Kept from the proof in the temp folder `tpf1b6e173_44ca_473e_a0b5_14ba5e75b1ef_CarMesh3D_AG5` (not on the delete-ready list until this item closes). Two findings stop the "apply": (1) a rebuild today does not give the committed mesh: the library's TransitConnect mesh was built 2026-11-24 and differs from today's build in 18 of 35 fields; (2) the script's `flagAddThisVehicleToReferenceList = 1` makes a finished build rewrite `README.md`, `Data\referenceVehicles.csv` and a picture in `Images\vehicles`, also when a working or demo copy is built. Wider (the lead's read-only survey, `Project_CarMesh3D\scratch\meshAges.log`): of the 34 library meshes, 31 were built on 2026-11-24 with 11 lamp names and no further-lamps table; only the Fit (12-08) and the CX3 (11-27) have today's 31 lamp names; only the Fit has saved flips or label edits. In `Data\` the scripts that do not replay flips are the TransitConnect's and the Frontier's (the other four of the six are not in `Data\`). Answered 12-27 18:17 (Q177 A, D042): meshes checked through the ladder are what other repos need; no batch rebuild; the regenerated script waits, unapplied, until the TransitConnect is walked. The item as first written: six vehicles' build scripts are older copies that never replay saved face flips (TransitConnect, Frontier, Civic FL5, Camry XV30LE, Accord LX, Accord SE), so Turn Faces Outward's work would be ignored by their builds; the TransitConnect has a working copy. Next: Sean says whether Claude regenerates the TransitConnect's script from the template (design file, F5, DF11).
  - W032 (Sean, light): a vehicle with no built mesh cannot move on the ladder (Build needs gate 2, gate 2 needs gate 1, gate 1 needs a mesh); 3 such folders are in `DataSomeday`. Answered 12-27 15:36 (Q173 A, D037): an import step before the ladder, "Import the model". Next, Claude's: the row in the transitions table and the action in P4 (design file, DF07).
  - W034 (Claude, waiting): `fcn_CarMesh3D_assess_faceDirections` keeps a memo (a persistent, about lines 145 to 159) keyed by the mesh's Vertices and Faces only, while its result also reads the glass labels through `fcn_CarMesh3D_outwardSides`; a change of which faces are glass with the same shape gives the old result until the function is cleared (found by the reviewer of gather, 12-27 18:38; read from the code, not shown by a run). Fix: add `LabelFacePart` and `LabelPartNames` to the key, with a test that changes only the glass labels. Until then `fcn_CarMesh3D_processGather` empties that memo before each check, about 10 s a full gather (design file, RL35). Resumes when: the file is no longer frozen (P5).
  - W033 (Claude, waiting): the "set aside" dialog says the copy is "listed as unfinished work", and no code lists set-aside folders; 2 exist in `Working\` (design file, DF13). Resumes when: P5.

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix moves to Details or Bugs.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to. Full text of every open Q and T: the answer queue (`Project_CarMesh3D\answerQueue\openItems.json`; snapshot `Project_CarMesh3D\Documents\Claude\open_items_snapshot_2026_12_02.json`). None is changed, closed or renumbered without Sean's permission (Sean, 12-02 01:41).*
- Q180 (12-28 14:24, W029; not yet clicked: Sean was away, so Claude proceeds on A and asks with clickable options at his next message). Sean's D021 says a stale stage-1 cache "is not used and the stage-1 mesh is made again". The cache holds the flips (the Fit's script replays them at its line 640 and saves the cache at 682), and no script can make stage 1 alone before P7 (RL64). Built as D021 says, a first build followed by changed flips locks the ladder: gates 1 and 2 cannot be checked, the build needs gate 2, and only a build remakes the cache (traced by a read-only reviewer on 12-28, not yet shown in a run; the same lock follows a changed script, parameters or raw mesh). What should a stale stage-1 cache do until P7? (A) Used and plainly reported, and remade at the next build: what today's windows do; D021 holds in full from P7. (B) Bring forward the part of P7 that makes stage 1 alone, so D021 holds now; P5 waits for it. (C) Keep "not used", and allow a build when a stale cache is the only obstacle: that build runs with flips gate 2 has not checked, an exception to D015. (D) Keep as built: the way out of the lock is to discard the working copy. Added 12-28 17:26, part of the same question under A: after a flip is taken away, gate 2 is answered on a mesh that still shows it turned, and a real build then moves gate 2 (against row TR08); not shown by a run, since the walk builds with a stand-in (design file, RL89).
- For Sean's reading before P5 (12-28 18:54, W029; the lead's rulings RL70 to RL89 are in the design file's 11.9, each reversible; none is a question yet, and each becomes a clickable Q when Sean is back): (1) RL77, row TR19 added to Sean's table: saving the same flips after the covers changed rewrites only the flips' record. (2) RL86, row TR24 added: a build that only refreshes its records. (3) RL87 and RL89: gate 2's fingerprint in the new process holds the covers and the flips file, so a gate 2 answer from today's windows is asked again. (4) RL82: import's own runner waits for P7, so the 3 no-mesh vehicles in `DataSomeday` still cannot move. (5) CG32: a real build can write outside its folder (`LargeData`; README, `referenceVehicles.csv` and a picture when the script's reference-list flag is 1); one real build of the Fit ran from a temp copy on 12-28 about 11:30. (6) CG31 and the walk: the Fit's "realism" review question cannot be answered (its fingerprint is not known), and approval and commit are reached without it, since approval needs one review answer. (7) Approval is refused on a "problem" answer; `recordAnswers` holds no comments or scores and approval writes no report. (8) Rows TR01, TR02, TR08, TR12, TR14, TR16 name fewer state moves than happen; end checks file promises, not state changes; `resume` has no action. (9) The plan's replay of every case against the windows' folders is not done (13 rows on one walk). (10) Dozens of test folders `tp*_CarMesh3D_*` (about 100 to 225 MB each) are in the Windows temp folder from 12-27 and 12-28, not on the delete-ready list, since Claude does not list that folder.
- Q150, Q151, Q152 (12-27, W029): answered A, A, A at 02:47 (D014): saving to the library needs all six gates; a gate not passed locks the steps below it; a step done before can always be reopened. Q154 answered A at 02:58 (D015), correcting the last point: going back is always possible, and a change saved there locks every later step until that step's gate is answered again.
- Q156, Q157, Q158 (12-27, W029): answered A, A, A at 04:28 (D017): overnight, unattended, Claude finishes P0b and does P1 and P2, stopping before P3; hidden painter and builds allowed while Sean is away; keep-awake asked for. Commits and pushes at each reviewed handoff (amended 04:32 after the commit test, L001).
- Q155 (12-27, W029): answered A about 03:17 (D016): the painter may be opened hidden now, for P0b's cases, on 12-27 only.
- For Sean's reading, not a question yet (design file, section 6.10, seen in runs on 12-27): DF15 (a gate held by an earlier gate can be answered, and the answer counts later); DF16 (gate 2's state follows the stage-1 cache, so a build makes it stale and a commit makes it pass again with no answer); DF18 (the painter's Save with nothing painted leaves a timestamped copy in `versions\` that counts as a change); DF19 (flips that match no face are not said); DF20 (the review's reading of stale answers depends on file times to the second; likely, not proven); DF21 (after gate 1 passes, "Mark lamps and glass" is disabled, so the first step's editor cannot be reopened); DF22 (an unreadable stage-1 cache stops the main window's redraw); DF23 (journal lines of the working copy do not reach the library at a commit). None has a W-item yet: Sean's reading decides which are faults.
- Q159, Q160, Q161, Q162, Q153 (12-27, W029): answered A, A, A, A, A between 13:30 and 13:37 (D019 to D023; D018 for CG11): the fingerprint memo goes; the build record and a start record are written when a working copy is made; the stage-1 cache records what it was made from; ON02 is found by a separate check that may read the journal. The code and design-file edits are Claude's, not yet made.
- Answer queue cleared 12-17 02:48 (Q142 A, D009): T110-T116, Q120, Q123, Q124, Q136 closed as stale; Q140 (A, D011) and Q141 (A, D010) answered. The queue is empty.
- Q125: **replaced by Q167, answered A on 12-27 about 14:14 (D030)**: Q-items in the chat, T-items in the answer queue; whether the window is open and writing is checked at the next T-item. As first asked: `answerQueue\answers.jsonl` has no answer after 2026-11-30 11:00, though T110-T115, Q120, Q123 and Q124 are open in `openItems.json`. Is the window open and writing to that folder? **Answered A (12-08 17:0x).** Result (12-09 01:00): the screenshot could not show MATLAB's windows (they belong to `matlab.exe`, which is not the granted "MATLAB R2025b"); Sean declined access to `matlab.exe`. Still unknown whether the window is open: Sean to check. (Since W018, a window opened after the 12-10 merge lists itself in `Working\openWindows`.)
- Q137: **answered A on 12-27 14:11 (D029)**; the fix and its test on the Fit are Claude's (W023). The question as asked, kept until the handoff: how should the build match a saved face flip to its face, now that overlay faces are lifted 2 mm after the flips are replayed? A the build finds each flip's face by matching against the faces' lifted positions (a trial lift), then flips those faces before the real lift (recommended: the saved points are the lifted face centres, so the match is exact; saved files unchanged; to be proved by a test on the Fit); B the window saves each flip at the face's position before the lift (changes what is saved; old saves need converting); C match on the saved direction too (weak: an overlay faces the same way as the surface under it). These replace W023's earlier A/B/C (C there, replay after the lift, is known not to fix the 6).
- Q163 to Q166 and Q138 (12-27, W029, W009): Q163 not answered by letter (replaced by Q164); Q164 A, Q165 A, Q166 A, Q138 A between 13:47 and 14:10 (D025 to D028): labels are judged by purpose (covers for gates 1 and 2, names for gate 4); the painter groups by label and loaded name on Save. The edits are Claude's, not yet made.
- Q170, Q171, Q172 (12-27, W024, W011, W031): answered A and C, A, A at 15:31 (D034 to D036): the Requests folder and `C:\Users\snb10\.claude` (read only) are approved, `Project_Kit` is not; `Documents/work queue.md` is removed from git; the TransitConnect's script is regenerated now, proved on a demo copy first. The work is Claude's.
- Q178 (12-27 20:02, W029, context, not asked yet; Claude proceeds on the default, D040): the seven `2026_CarMesh3D_Generic_*` vehicles are built from a body style: their mesh is an exemplar's, refit, and their scripts hold the call that replays face flips in a branch they never run. How should such a vehicle go through the ladder: does it have its own "Turn faces outward" step and gate 2, or do the exemplar's stand for it? Default until Sean says: the new process gives them an ordinary step 2 and raises no finding about their script (design file, RL48); no Generic vehicle is walked through the ladder before this is answered.
- Q173, Q174 (12-27, W032, W017): answered A, A at 15:36 (D037, D038): a new vehicle's first mesh comes from an import step before the ladder; the Fit's lost review paint is not put back (card #12 closes).
- Q175 (12-27 15:36): answered A, NOT applied: Claude's question called `figure.m` a test helper, and it is the stand-in `fcn_CarMesh3D_main` uses during a build (see `decisions.md` after D038). Replaced by Q176.
- Q176 (12-27, replaces Q175): answered A about 15:38 (D039): `figure.m` is committed under `Functions\quietFigures`; checked by a run; the `Utilities` copy is on the delete-ready list.
- The delete-ready list was emptied by Sean on 12-27 15:33 (the list's own header; "58 files are moving to recycle bin now").
- Whether `Utilities\quietFigures\figure.m` (now `scratch\shell_dev\quietFigures\figure.m`) goes into git: the repo's `.gitignore` leaves out `Utilities`.
- Disconnect Downloads from the chat sessions; T97's error text; the 10C tag.

### Tests to run
*Since D009 (12-17), testing is one panel at a time with working examples.*
- None. (T117, walk 1 of "Mark lamps and glass", was set aside by Sean on 12-27 15:30, D033: "It doesn't make sense to Sean, at least not yet, to refine visual clarity when the underlying decision clarity is missing." It is still listed in the answer queue's `openItems.json`; it comes back as a new T-step at P5.)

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
- B002 The lamp-functions window ("Wire the lamps") errors while it is built   (reported 2026-12-17 03:23 by Sean, a screenshot; recorded 03:24 by Claude)
  Symptom: "Unrecognized function or variable 'contentPanel'" in `fcn_CarMesh3D_editLampFunctions/drawContent` (line 592), from the panel's SizeChangedFcn (line 346), "Error while evaluating Panel SizeChangedFcn".
  Expected: the window opens with no error.
  Cause (read from the code, not yet reproduced): line 345 creates `contentPanel` with `'SizeChangedFcn', @(~,~) drawContent()`; MATLAB can call that callback while the panel is still being made, before `contentPanel` is assigned, and the nested `drawContent` then reads a variable that does not exist yet. Its `isempty(contentPanel)` guard cannot help, since the variable is not even empty.
  Fix (proposed): `contentPanel = [];` before line 345, so the guard returns; a test that builds the window hidden and checks no error. Not yet known why it shows now (possibly the newly installed MATLAB release calls SizeChangedFcn earlier).
  Seen again 03:24 after a restart, from T117's command: the painter builds this panel inside its own (visible) window (`fcn_CarMesh3D_paintLabels` line 1154), so B002 blocks walk 1.
  Repro: not reproduced hidden: `script_test_fcn_CarMesh3D_editLampFunctions` PASS in a batch R2025b (62 s, `Project_CarMesh3D\scratch\B002_repro_log.txt`). H1 (likely): a visible window lays out the panel while it is made and calls SizeChangedFcn then; a hidden one does not. Not tested: it would need a visible window on Sean's screen.
  Fix (03:30, in `Project_CarMesh3D\scratch\shell_dev` only): `contentPanel = [];` before the panel is made, and a revision-history entry. Tests with the dev copy first (`which` checked): editLampFunctions PASS (65 s), lampSources PASS (18 s), no timers left (`B002_devTest_log.txt`). Deploy dry run: only `fcn_CarMesh3D_editLampFunctions.m` would change.
  Guard: none automatic yet (the failing case needs a visible window); Sean's T117 run is the check.
  Deployed 2026-12-17 05:41 (Sean's OK 05:41, "Yes, deploy B002") by `tools\zz_deploy_shell(true)`: only this file changed (+12 lines); repo backup in `Project_CarMesh3D\backups\shell_20261217_054151`. Tests from the repo copy (`which` = repo, fix line present): editLampFunctions PASS (52 s), lampSources PASS (24 s), no timers left (`B002_repoTest_log.txt`).
  Status: deployed, not committed; waiting on Sean's T117 rerun (the visible-window check).
- (W009 is a finding, not yet a B-item)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- L001 (Sean, 2026-12-27 04:31) "Sean's experience is that this shouldn't raise a permissions request, as long as the git skill is followed." Tested at once: `git add`, `git commit -F <message file>`, `git fetch origin` and `git push -u origin claude/...` ran with no prompt (Sean, 04:32: "Sean saw no prompts at all."). Claude had planned an unattended night with no commits, for fear of a prompt it had not tested. → proposed layer: skill (`git-workflow`: say plainly that its forms raise no prompt, so unattended work commits at each reviewed handoff), and a general point for the kit: test a feared prompt while the user is present, do not plan around it untested.
- L002 (Sean, 2026-12-27 15:48) "Sean doesn't need to be involved in, for example, where and whether a 'quiet figure' command lives. ... please proceed in an unattended mode (or style), where possible. Nearly all the defaults thus far provided as Q panels have been spot-on ... Sean is biased toward keeping to the core principles of the original design document ... and generally wants to avoid exceptions. The one area where Sean's inputs seem to have helped were issues of context, e.g. the 'why'". After about 20 clickable questions in one afternoon, most of them answered with the recommended option. Full words in D040. → proposed layer: global ("Questions from Claude": ask a person for context and for judgement of qualities; a detail choice with a clear default under the project's stated principles is decided, recorded as Claude's own, and not asked), and project (this repo: the option with no exception to the design file wins).
- L003 (Sean, 2026-12-28 07:09; his words were not kept, only the earlier session's paraphrase) "treat compute as a constraint". After a night in which five to six top-model agents ran in parallel, were resumed with very large contexts, and the usage limit stopped the work part-way through a phase. The six working changes Sean confirmed are in D043 (Q179 A, 07:34). → proposed layer: global ("Working method": fit the model to the task, fresh agents with short briefs, the lead runs long tests as batches, at most two builders at a time, a commit at each small reviewed step).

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
- 2026-12-17 ~~T110, T111, T112, T113, T114b, T115, T116~~ and ~~Q120, Q123, Q124, Q136~~ closed as stale, not run (Sean's Q142 A, D009, 02:47): testing moves to per-panel working examples; Q124's default A is applied as card #4 (W005); Q136's colour is judged in the Mark-lamps-and-glass walk (#2). T110's last note (12-17 1:59 AM) led to W025 and Q140. Records only; no code changed.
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
