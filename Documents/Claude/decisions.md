# Decisions: CarMesh3D
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-02 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-02 01:45 ET · Sean Brennan
CarMesh3D moves from the Claude app (chat) to Claude Code, under the kit's rules. All choices A in the kit's move table (`_Kit\docs\carmesh3d_move_to_code_2026-12-02.md`): Q160 keep the 10 MB rule for static files; Q161 the answer queue is posted through `zzPostItem` run with `matlab -batch`; Q162 the git network budget and log are dropped; Q163 MATLAB and GUI lessons go into GUI rules section G; Q164 naming C5-C9 into the naming table; Q165 the `carmesh3d-working-rules` skill becomes a pointer to this repo. Questions wrapping at Q99, pushing to `main` through `zzGit`, and the "(01:23)" label are retired (Sean's choices of 2026-11-27, KIT-D001, D005, D022).  ← Q160-Q165 (kit)
Why (Sean, 01:08): "I'd like to stop the scope/environment overflow issues seen in that project"; most of its issues were MATLAB not set up right, which the kit's MATLAB rules fix.
Affects: CLAUDE.md, CLAUDE.local.md, this work queue (W001-W011), W005, the skill. Decisions before 2026-12-02: `Project_CarMesh3D\Documents\Claude\decisions.md` and the claude.ai project's `claude/work_queue.md`; the lasting ones are in the GUI rules (G1-G44) and CLAUDE.md.

## D003 · 2026-12-10 12:5x ET · Sean Brennan
The main window judges whether the build is current from a fingerprint of its inputs, not from file times: each build saves a small record of what its inputs held (labels, face flips, script), and the mesh is out of date only when that record no longer matches; the painter and Turn Faces Outward stop rewriting files whose content has not changed.  ← Q126 A
Why (Sean, 12:49): "it looked like the mesh rebuilt each time after verification, even when there were no changes to the mesh since the last time it was built."
Affects: W013, `fcn_CarMesh3D_main`, `fcn_CarMesh3D_paintLabels`, `fcn_CarMesh3D_fixFaceDirections`.

## D004 · 2026-12-10 12:5x ET · Sean Brennan
A gate whose check is not built yet (match specs, every lamp has a kind, every lamp wired, sign off) passes when the step above it is done (the build, the lamp kinds, the lamp functions saved, the review approved); its tooltip says the pass is implied.  ← Q127 A
Why (Sean, 12:49): leaving them unlit "implies that the user needs to go back rather than progress"; the placeholders themselves stay.
Affects: W014, `fcn_CarMesh3D_main` (refresh, the progress bar).

## D005 · 2026-12-10 12:5x ET · Sean Brennan
The 2009 Honda Fit as committed from the main window on 2026-12-08 goes into git now (claude branch, Sean merges), as the vehicle handed to the AnimateCar3D work.  ← Q128 A
Why (Sean, 12:49): "this model should be good enough for us to pass on to the animated code", before an agent starts the animator work.
Affects: W015, `Data/BodyStyles/Hatchback/2009_Honda_Fit_Sport/`.

## D006 · 2026-12-10 16:02 ET · Sean Brennan
Each visible CarMesh3D window leaves a small file in `Working\openWindows\` while it is open (its window, vehicle, MATLAB process ID and start time), removed when it closes; Claude checks a file's process ID to tell an open window from one left by a crash, and the main window offers recovery when it finds one left by a crash. A file, not an environment variable: a variable set in Sean's MATLAB never reaches Claude's MATLAB (Q134 discussion, 15:37).  ← Q134 A
Why (Sean, 15:04): "mostly I want to just have a way for Claude to detect if the GUI is actually open, so that Sean doesn't have to be queried over and over again"; and a flag "left high from a previous run … will let us perhaps initiate any recovery process."
Affects: W018, the CarMesh3D windows, `zz_deploy_shell`.

## D007 · 2026-12-10 17:09 ET · Sean Brennan
CarMesh3D_2026_12_10_alpha is a full release, not marked "pre-release" on GitHub, so installers that ask for the latest release find it.
Why (Sean, 17:09): "Did not set it for a pre-release just because the only repo ingesting it right now is the animator."
Affects: W019, REQ_AnimateCar3D_W003. If another repo starts installing CarMesh3D, it gets this alpha as the latest release until a later one.

## D008 · 2026-12-15 02:03 ET · Sean Brennan
The project's goals are G1-G3 as Claude drafted them at the card conversion (2026-12-15 01:58): G1 a downloaded model becomes a finished, checked vehicle through the main window, every mark telling the truth; G2 every saved mesh is right and stays right; G3 the rules and way of working each live in one current place. ← Q139 A ("yes, keep them").
Affects: every card in `work_queue.md` names one of these goals.

## D009 · 2026-12-17 02:47 ET · Sean Brennan
Testing moves from T-steps through the main window to working examples, one panel at a time: each panel is made to work as intended standalone (opened alone on a demo copy of the Fit, used as a real job; Claude's code tests check the details), and the main window is tested only for how it gates the move into each panel. The answer queue is cleared: T110-T116, Q120, Q123, Q124 and Q136 are closed as stale (Q124's default A, apply the drafted doc edits, is applied); Q140 and Q141 stay. The first walk is "Mark lamps and glass".  ← Q142 A, Q143 A
Why (Sean, 02:45): items "from tasking assigned three weeks ago" are "so far out of Sean's context that it's essentially a new start", and "it's also unclear how many of these are still concerns"; "we should go through the menu increasingly with working examples and not test cases. It's working well enough it seems that we're trying to polish it more than foundationally fix it." "Conceptually, the correct way to do this is to make sure that every single panel works as intended and standalone. We should only have to go back to the main menu to test how transitions from the main menu into subpanels are being correctly or incorrectly gated."
Affects: the work queue's cards #1-#3, #8, #13-#18 (closed or changed); how T-steps are written from now on; W005 (Q124 A).

## D010 · 2026-12-17 02:47 ET · Sean Brennan
The 4 faces that became glass on the Fit after gate 1's Yes (12-08) are a slip: Claude puts them back (the 2 nose faces to trim, the 2 headlamp faces to light) in the Fit's working copy, and Sean then looks and answers the gate again.  ← Q141 A
Affects: W025, `Data/BodyStyles/Hatchback/2009_Honda_Fit_Sport/labelEdits_2009_Honda_Fit_Sport.mat` (through the working copy).

## D011 · 2026-12-17 02:48 ET · Sean Brennan
In the main window, a gate that has not passed (unanswered, out of date or failed) holds everything below it: the implied gates below show gray "not checked", and the top bar and "n of 6 checks passed" count only down to it.  ← Q140 A
Why: from Sean's T110 note (12-17 1:59 AM): "The sequencing (top to bottom) implies to Sean that any red item at top will automatically clear items below it. E.g., red items are always required 'next' items."
Affects: W002 (card #3), `fcn_CarMesh3D_main`; refines D004 (an implied gate now also needs every gate above it passed).

## D012 · 2026-12-25 01:52 ET · Sean Brennan
For the process-structure design (`Documents/Documentation_CarMesh3D_processStructure.md`: five layers, so that data flow and process state are debugged with no window): (1) the build pipeline moves out of each vehicle's script into one shared function, but last, after the other phases, the Fit first, kept only if the Fit's built mesh has the same fingerprint; (2) agents may do phases P0 to P4 (new functions and tests only, no window changed) without asking, and stop before P5; (3) a vehicle's process state is always worked out from its files, the journal only a record for people: "A seems like a good plan, but please identify ways to speed up the reporting process, if possible."  ← Q144 A, Q145 A, Q146 A
Why (Sean, 01:38): "the debugging process requires significant interaction with the GUI, but the GUI seems to be a poor location to debug what is essentially state flow issues"; the design is "to hand to an agent or a set of agents and have them, as much as possible, refine the design and do the debugging without needing significant input from Sean."
Affects: the design file (section 6.7 added for the report's speed); `fcn_CarMesh3D_main` and the editors from P5 on; W002, W027, W028, W023 and W009 land in its plan (section 13). No W-item made yet: this was a thinking turn.

## D013 · 2026-12-25 19:51 ET (recorded; clicked in the chat between 11:27 and 19:51) · Sean Brennan
For the process-structure design, after Sean's review of 11:21: (1) the test cases are listed first, from the table of allowed transitions, and each case's folder is made by a script that presses today's windows' own controls in a hidden batch; Sean makes none by hand and reads the transitions table and the list of differences; (2) a repair of an off-nominal folder runs without asking only when it touches nothing a person made (and writes a journal line); every other repair asks first and keeps the old file; (3) the supervisor is a script check in the suite plus a fresh read-only reviewing agent at every handoff, given the constraints, the diff and the test log; the lead session commits only after a pass.  ← Q147 A, Q148 A, Q149 A
Why (Sean, 11:21): "there needs to be a supervisory agent that makes sure that key architectural constraints are kept and not violated accidentally or through design drift during the build process"; on recording today's interface as the test: "Sean is a bit doubtful of this, simply because it assumes that all the branch situations are going to be explored"; folders should be read as nominal, error, or "off-nominal but correctable", with "perhaps an interface or state recovery system ... that guides the folder back toward nominal condition"; and "the specific agent rules could be very carefully listed, including guardrails that keep agents within their own swim lane during the build."
Affects: the design file (sections 1.1, 3.1, 6.8, 6.9, 11.2, 11.4 to 11.8, 12, 13 added or rewritten). Changes D012 (2) in one respect: P0 and P0b now each end with a reading by Sean (the two tables; the question lines of the differences list). No W-item made yet; nothing built.

## D014 · 2026-12-27 02:47 ET · Sean Brennan
The ladder's rules for what may be done, where today's code and the intended process differed (found in P0 of the process-structure design, by reading `fcn_CarMesh3D_main`): (1) a vehicle is saved to the library only when all six gates are passed or implied; today the code needs only one changed file and Sean's OK; (2) a gate that has not passed locks the steps below it, so "Name each lamp", "Wire the lamps" and "Review all gates" no longer open on a built mesh alone; (3) a step that was done before can always be reopened, as the main window's design file says, though the code locks "Turn faces outward" and "Build" again when the gate above stops passing.  ← Q150 A, Q151 A, Q152 A
Why: Sean said "GO on P0" (02:32); the three were the rows of the allowed-transitions table that only Sean could settle. (2) extends D011 from the marks shown to what may be pressed.
Affects: the design file (sections 6.9 and 6.10; rules R5 and R7); `fcn_CarMesh3D_main` from P5 on; W029 (card #17). Nothing built yet: these are what the new actions and their test cases will enforce.

## D015 · 2026-12-27 02:58 ET · Sean Brennan
One rule for what is open on the ladder, with no exception: a step is open only when every gate before it is passed or implied. Going back to an earlier step is always possible; saving a change there makes that step's gate stale, which locks every later step until the gate is answered again.  ← Q154 A
Why (Sean, 02:57): "Sean's assumption is that a step lower in the ladder, if reopened and changed, can (and perhaps should) lock the previously open steps above that ladder rung. In other words, getting to step 4 of approvals, and then going back to step 2, this may again lock steps 3 and 4 again until step 2's verification is done."
Affects: replaces the part of D014 (3) that Claude had written as an exception ("or the step was done before"): a later step that was done before does not stay open. With gate 1 stale, "Turn faces outward" locks too, which is what today's code does; so for that case the code was right and the main design file's "an earlier row is always allowed" is read as "going back is always possible". The design file's rows TR07 and TR09, rule R5 and line DF01.

## D016 · 2026-12-27 03:22 ET (recorded; clicked about 03:17) · Sean Brennan
Claude may open the painter (`fcn_CarMesh3D_paintLabels`) hidden, in a separate MATLAB batch, now, to make the test cases that save label edits, though it is a large window that has taken the cursor before.  ← Q155 A
Why: Sean's "GO on P0b" (03:00); the cases are to be made through the real windows (Q147 A, D013).
Affects: P0b of W029 only, on 2026-12-27. It is not a standing permission: a later run of the painter while Sean is at the computer is asked for again (`CLAUDE.md`, Gotchas).

## D017 · 2026-12-27 04:28 ET · Sean Brennan
For the night of 2026-12-27, while Sean is away (Sean, 04:27: "Sean is in need of rest now. Please continue in unattended mode."): (1) Claude finishes P0b, then does P1 (the layer check, the vehicle-record functions) and P2 (the mesh forms), and stops before P3; (2) hidden MATLAB batches may open the painter and run builds as the cases need, until Sean writes in the chat again; (3) Claude may ask the app to keep the computer awake until the work ends.  ← Q156 A, Q157 A, Q158 A
Also (Sean, 04:12, "Yes, please do that"): P0b gains two speed items: one case under the profiler, and saved starting states so a shared setup is made once.
Claude's own limits for the night, stated to Sean at 04:27 and not objected to: no commits (a commit raises a prompt nobody is there to answer), nothing deleted, no frozen file changed, no window switched over.
Affects: W029 (card #17). (2) and (3) end when Sean returns.

## D018 · 2026-12-27 13:27 ET · Sean Brennan
Loading a mesh in order to fingerprint it is an allowed exception to AC7 ("a mesh is loaded from a vehicle's files in one function only (L2)"). Sean, 13:27, in the chat: "For the handoff, one of the concerns is an exception for fingerprinting a file. That seems fine."
Claude's reading, to be corrected if wrong: this answers contract point CG11 (`fcn_CarMesh3D_recordFingerprints`, layer L1, loads the raw and built mesh to fingerprint them). It does not yet answer CG10 (the kept fingerprint for files over 1 MB), which Sean asked about in the same message.
Affects: design file `Documents/Documentation_CarMesh3D_processStructure.md`, AC7's wording and CG11 (not yet edited); the layer check needs no change, since it does not see this load.

## D019 · 2026-12-27 13:30 ET · Sean Brennan
`fcn_CarMesh3D_recordFingerprints` loses its memo: every watched file is read and fingerprinted at every call, so AC5 holds with no exception.  ← Q159 A (closes CG10)
Why: Sean asked (13:27) whether the concern was that large files make fingerprinting slow. Measured at 13:29 on all 34 vehicles in `Data` (`Project_CarMesh3D\scratch\claudeRun_CG10_timing.m`, log `CG10_timing.log`): a whole folder read fresh takes 0.033 s (median) and 0.085 s (slowest); with the memo 0.027 s and 0.055 s; the largest watched file is 1.41 MB. Not covered: larger vehicles than today's, a slow or networked disk.
Affects: `Functions/fcn_CarMesh3D_recordFingerprints.m` and its test (edit not yet made; `FlagFresh` then has nothing to do and is to be removed or kept as a no-op, with its callers checked); design file CG10.

## D020 · 2026-12-27 13:31 ET (about) · Sean Brennan
A folder with no build record: the record is written when a working copy is made, from the library's inputs. It assumes the library's built mesh was made from the library's inputs, as today's main window assumes. Nothing in `Data` is written.  ← Q160 A (settles CG20; with CG1 and R8's gap)
Why: of the four options put to Sean (A this; B write records once into all 34 library folders; C keep today's file-time rule as the one fallback; D keep as built, which hides a saved label edit until a build), A removes the file-time rule without writing to `Data`.
Affects: a new L4 action in P4; `fcn_CarMesh3D_meshForm`'s header ("THE NO-RECORD RULE IS A STOPGAP") and the design file's 5.2, CG1, CG20 and R8 (not yet edited). Still open: what a library folder viewed directly, with no working copy, shows.

## D021 · 2026-12-27 13:33 ET (about) · Sean Brennan
The stage-1 cache records the fingerprints of the inputs it was made from. Every reader compares them first; a stale cache is not used and the stage-1 mesh is made again.  ← Q161 A (settles CG21)
Why: the cache can be stale for two reasons, the main window's Commit skipping `cache\` and git not carrying it; only a check at each use covers both. Options not taken: B Commit copies `cache\` too; C both.
Affects: P4, the build script and `fcn_CarMesh3D_meshForm` (forms stage1 and labeled); design file CG21, DF16 and the F3 correction (not yet edited). Not measured: the cost of making the stage-1 mesh again.

## D022 · 2026-12-27 13:35 ET (about) · Sean Brennan
Row ON02 ("a file changed outside the windows": an edit file's fingerprint changed and the journal has no line for it) is found by a separate folder-health check, which may read the journal and reports it as a notice. Gather and decide still never read the journal; AC5 stands unchanged.  ← Q162 A (settles CG3)
Why: ON02 never changes the state (the fingerprints give it), so it need not be among the facts the state is decided from. Options not taken: B gather reads the journal for this one fact, with an exception in AC5; C drop row ON02.
Affects: one more function in P3; design file 6.8 (ON02), CG3 and the layer list of `fcn_CarMesh3D_checkLayers` (not yet edited). Known weakness: journal lines made in a working copy are lost at Commit today (DF23, CG13), so "no line" is true too often until that is fixed.

## D023 · 2026-12-27 13:37 ET (about) · Sean Brennan
Making a working copy writes a small record in `Working\<ID>\` (never in the library) of what the copy started from: the library's fingerprints at that moment. The state report can then say that the library changed since the copy was made, and Commit can refuse or warn.  ← Q153 A (row ON08, DF06)
Why: today nothing notices a library copy that changed under a working copy, and a Commit would write the older files over the newer. Option not taken: B leave as today.
Affects: P4, written in the same step as D020's build record; design file 6.8 (ON08), DF06. Known weakness: working copies that exist today have no such record until they are made again. Whether Commit refuses or only warns is not decided.

## D024 · 2026-12-27 13:44 ET · Sean Brennan
Adds to D023: the check "has the library changed since this working copy was made?" is made at every level of the ladder, not only at Commit. Sean, 13:44, in the chat: "For q153, Sean is thinking about having this test done at every level of the ladder".
Claude's reading, to be corrected if wrong: the comparison of the start record with the library's present fingerprints is one of the facts gathered for every state report, file by file, so the report can say which step's material changed in the library (labels: step 1; flips: step 2; and so on) before any action at any step. Measured cost of fingerprinting one more folder: about 0.03 s (D019's run).
Affects: P3 (gather, the facts' fields) as well as P4; design file 6.8 (ON08). Not decided: what each step does when the check finds a change (warn, or refuse as row ON08's class "error" now says).

## D025 · 2026-12-27 13:47 ET · Sean Brennan
The painter's two uses are told apart by purpose, not by window: marking covers (glass and lens, so the faces beneath can be clicked; step 1) and naming faces correctly (step 4). Gate 1's answer rests only on which faces are covers, gate 4's only on the names, and a saved edit is judged by what it changed. Row TR02 becomes two rows, since the test held.  ← Q164 A (replaces Q163, which Sean did not answer by letter)
Why (Sean, 13:44, answering Q163): "the labeling at the first step is so that glass atop a face will not block a click onto the face below in order to correct wrongly directioned faces. But the second usage is indeed to label faces correctly. The issue here fundamentally is a tool that is very similar across two different steps is being used foundationally for very different purposes."
The test (13:47, `Project_CarMesh3D\scratch\claudeRun_Q164_test.m`, log `Q164_test.log`; the Fit's 13 edits changed in memory and replayed on its stage-1 mesh, nothing written): rewording a note, renaming a lamp, changing a colour or removing a lamp edit left the covers fingerprint the same; removing or retyping a glass edit changed it. A cover change also changed the names fingerprint (the table of which lamp a cover lies over), so the dependence runs one way, covers to names. Limits: one vehicle; "covers" as Claude defined it (a face's part is glass or light, with its also-parts); the covers fingerprint needs the edits replayed on the stage-1 mesh, whose cost is not measured and which depends on D021.
Affects: design file 6.9 (TR02), DF21, card #1 (W-items there), gather's facts in P3, a per-purpose fingerprint in L1 or L2 (not yet edited or built).

## D026 · 2026-12-27 13:49 ET (about) · Sean Brennan
For gate 1, glass and lamp are one kind of cover: gate 1 rests only on whether each face is a cover at all. A face changed from glass to lamp, or back, is naming work and touches gate 4 only.  ← Q165 A
Why: the purpose Sean stated for step 1 (D025): a cover must not block a click on the face beneath. Option not taken: B keep glass and lamp apart.
Affects: the covers fingerprint of D025 (one code for glass or light, not two); the wording of gate 1's question may no longer say what the gate checks, which is not decided.

## D027 · 2026-12-27 13:57 ET (about) · Sean Brennan
Gate 2 ("Do the faces point outward?") rests on the saved flips and on which faces are covers. It goes stale when either changes; naming work does not touch it. It never follows the stage-1 cache or any other derived file.  ← Q166 A (settles DF16's "Sean's reading asked for")
Why: newly uncovered or newly covered faces may need turning; the whole label file (the design file's wording until now) would make naming a lamp lock step 4, against D025. Options not taken: B the flips only; C the flips and the whole label file.
Affects: design file 6.10 (DF16), rule R-rows for gate 2, gather's facts in P3 (not yet edited). Not checked: how often covers change late in real use.

## D028 · 2026-12-27 14:10 ET (about) · Sean Brennan
The painter keeps a name written into a paint edit: on Save it groups faces by their label and by the name they were loaded with, so a named edit keeps its name.  ← Q138 A (W009, card #10; first asked 2026-12-14)
Why: options not taken were B a Note field, C leave as it is (names rewritten on Save).
Affects: `fcn_CarMesh3D_paintLabels` (its saveEdits), W009. The fix is Claude's work item now.

## D029 · 2026-12-27 14:11 ET · Sean Brennan
The build matches a saved face flip to its face against a trial lift: it finds each flip's face by the faces' lifted positions, then flips those faces before the real 2 mm lift of overlay faces. Saved flip files are unchanged.  ← Q137 A (W023, card #8; first asked 2026-12-14)
Why: options not taken were B save each flip at the face's position before the lift (old saves need converting), C match on the saved direction too (weak). The claim that the saved points are the lifted face centres was read from the code on 12-14 and is not proved by a run: a test on the Fit comes first.
Affects: the build's flip replay, W023. The fix is Claude's work item now.

## D030 · 2026-12-27 14:14 ET (about) · Sean Brennan
In this repo, questions (Q-items) go out as clickable options in the chat and are recorded here; tests (T-items: things Sean runs in MATLAB and judges) still go to the answer-queue window with `zzPostItem`.  ← Q167 A (replaces Q125; changes Q161 A of 2026-12-02 for Q-items)
Why: the repo's rule (every Q and T through the answer queue, never only in the chat) and the kit's rule of 2026-12-07 (clickable options in the chat) disagreed; on 12-27 eleven questions went out in the chat only and were answered within minutes. Options not taken: B everything in the chat; C the repo's rule as written.
Affects: `CLAUDE.md` (Commands, Conventions), edited on the `claude/` branch for Sean's review at the merge. Still unknown: whether the answer-queue window is open and writing (Q125's matter), which matters again at the next T-item.

## D031 · 2026-12-27 14:15 ET (about) · Sean Brennan
Claude develops the main window and its child windows directly in the repo on the `claude/` branch: no dev copy, no deploy step. Before editing a file of a window that is open (seen in `Working\openWindows`), Claude asks Sean to close it.  ← Q168 A (W006, card #5)
Why: the dev folder added a copy step (on 12-14 it listed 11 files as changed that differed only in line endings) and which-copy checks; on 12-27 P0b, P1 and P2 were built in the repo with no dev copy. Options not taken: B keep the dev folder and deploy; C the branch for new files, the dev folder for the windows until P5.
Affects: `CLAUDE.md` (Commands: Dev copies, Tests), `scratch\shell_dev` and `tools\zz_deploy_shell.m` (retired only after Claude has checked that `shell_dev` holds nothing the repo lacks; not yet checked). Not yet tried: the open-window check used before an edit.

## D032 · 2026-12-27 14:24 ET · Sean Brennan
The run of the 61 pressable cases, which opens the painter hidden, may run now with Sean at the computer; Sean accepts that the cursor may jump, and PAUSE stops the batch.  ← Q169 A
Why: Claude's question of 14:21 asked for a hidden 28-minute run and did not say the painter was in it; D017's permission for the hidden painter had ended when Sean came back. Options not taken: B only the cases without the painter; C wait until Sean is away.
Affects: that one run (14:25 to about 14:56). It is not a standing permission (`CLAUDE.md`, Gotchas).

## D033 · 2026-12-27 15:30 ET · Sean Brennan
T117 (the walk of "Mark lamps and glass" on its own) is set aside until the process structure gives the decision clarity it depends on. Sean, 15:30, in the chat: "T117 eval started earlier, but Sean abandoned it due to confusion about process flow. This clarity of process is being developed in current work. It doesn't make sense to Sean, at least not yet, to refine visual clarity when the underlying decision clarity is missing."
Claude's reading, to be corrected if wrong: the panel walks of D009 (card #2, W026) and the visual questions that hang on them (the odd-glass colour, W007, card #9) wait for W029; they come back as new T-steps when a window is switched over (P5), written against the new process. T117 is not rerun as posted.
Affects: cards #2 and #9 (Waiting on W029); T117 comes off "Tests to run". Left unverified by this: bug B002's fix (deployed 12-17, on this branch) has only passed hidden tests; the fault showed only in a visible window, and T117's rerun was to be its check.

## D034 · 2026-12-27 15:31 ET · Sean Brennan
Two folders join the approved list in `CLAUDE.local.md`: the shared requests folder `C:\Users\snb10\Desktop\Claude\Requests` (requests and receipts only), and `C:\Users\snb10\.claude` read only (settings, skills, hooks; never other sessions' transcripts). `C:\Users\snb10\Desktop\Claude\Project_Kit` is not added.  ← Q170 A and C (W024, card #14)
Why: the rules send Claude to these folders, and skill folder-access allows only listed ones. Option B (Project_Kit, read only) was not ticked, so the global rule that points to `Project_Kit\session_markers.json` cannot be followed from this repo.
Affects: `CLAUDE.local.md` (edited, with Sean's ticks and the time); W024 closes.

## D035 · 2026-12-27 15:31 ET · Sean Brennan
Claude removes the tracked file `Documents/work queue.md` (2026-11-24, out-of-date rules) from git with `git rm`, in a commit on the `claude/` branch that Sean reviews at the merge.  ← Q171 A (W011, card #11)
Why: the project's rules and record live in `CLAUDE.md` and `Documents/Claude/` (D002); git history keeps the old file. Option not taken: B keep it.
Affects: card #11, which closes once the delete-ready list (holding the other old notes file) has been run.

## D036 · 2026-12-27 15:31 ET · Sean Brennan
The TransitConnect's build script is regenerated from the template now, so that its build replays saved face flips: proved first on a demo copy (the build runs and its mesh is compared with today's), then applied to the working copy for Sean to save. The other five vehicles with old scripts wait.  ← Q172 A (W031; design file F5, DF11)
Why: only the TransitConnect has a working copy. Options not taken: B leave all six until the shared build function (P7); C regenerate all six now.
Affects: W031 becomes Claude's work; the five others stay listed there.

## D037 · 2026-12-27 15:36 ET · Sean Brennan
A new vehicle's first mesh is made by an import step before the ladder, "Import the model" (step 0): it needs no labels and no flips. The ladder then starts with a mesh, and D015's one rule keeps no exception.  ← Q173 A (W032; design file DF07)
Why: today a vehicle with no built mesh cannot move (Build needs gate 2, gate 2 needs gate 1, gate 1 needs a mesh); three such folders are in `DataSomeday`. Options not taken: B Build allowed once, ungated, when no mesh exists; C leave it, new vehicles built outside the window.
Affects: one new row in the design file's transitions table (6.9) and one new action in P4; the case catalogue's TO-DO for a "first build" row. Not yet edited.

## D038 · 2026-12-27 15:36 ET · Sean Brennan
The Fit's 36 faces of lost review paint (badge trim, side markers, door-handle trim; lost at the 12-08 save) are not put back. Card #12 closes.  ← Q174 A (W017)
Why: Sean parked it on 12-10 as nearly invisible. Options not taken: B put the paint back and review again; C keep it parked.
Affects: W017 closed as not wanted; `Documents/Review_CarMesh3D_Q130_FitReviewPaint.md` stays as the record.

## (no decision) · 2026-12-27 15:36 ET · Q175 answered A, NOT applied
Sean answered Q175 with A (move the helper `figure.m` to Claude's tools folder, out of git). Claude did not apply it: the question described the file wrongly. It is not a test helper. `fcn_CarMesh3D_main` puts its folder first on the path while it runs a vehicle's build script (main, `fcn_INTERNAL_quietFolder`, about line 2637), looking in the repo's `Utilities\quietFigures` and then `Functions\quietFigures`; the repo's copy is in `Utilities\`, which git ignores, and a tracked test (`script_test_fcn_CarMesh3D_quietFigures.m`) depends on it. Moving it out would not be what Sean was asked. The matter is asked again, correctly, as Q176.

## D039 · 2026-12-27 15:38 ET (about) · Sean Brennan
The build's hidden-figure stand-in, `figure.m`, is committed under `Functions\quietFigures`, where the main window already looks second; the copy in `Utilities\quietFigures` (which git ignores) goes on the delete-ready list.  ← Q176 A (replaces Q175)
Why: no other computer got the file, and its tracked test would fail there. Options not taken: B keep it in `Utilities` with a `.gitignore` exception; C leave it.
Checked by a run at 15:41 (`Project_CarMesh3D\scratch\Q176_check.log`, `Q176_tests.log`): with `Functions` and `Data` on the path as the demo script sets them, `figure` is MATLAB's own; with the new folder first, windows asked for as visible or by number stay hidden; the two copies' code lines are equal; `script_test_fcn_CarMesh3D_quietFigures`, `checkNames` and `checkLayers` pass. Until the old copy is recycled the main window still finds that one first.
Affects: `Functions/quietFigures/figure.m` (new, with a header warning that nothing else may put the folder on the path). Risk kept in mind: any `addpath(genpath(...))` on `Functions` would replace MATLAB's `figure`; none exists in the repo today.

## D040 · 2026-12-27 15:48 ET · Sean Brennan
Claude keeps to the primary goal and proceeds unattended, on its recommended defaults, in parallel where it can. Sean, 15:48, in the chat:
- "try to avoid task drift and to keep on task toward the primary goal, which is to build out a process that handles very clearly the data flow, decision flow, and structuring that underlies the CarMesh work. ... Sean doesn't need to be involved in, for example, where and whether a 'quiet figure' command lives."
- "there is some time urgency to the CarMesh build-out because other repos need actual working meshes in order to proceed. For example, the animation repo. So if there are ways to parallelize work, please consider this. As well, please proceed in an unattended mode (or style), where possible. Nearly all the defaults thus far provided as Q panels have been spot-on, and so Sean is having more trust now in the decisions."
- "Sean is biased toward keeping to the core principles of the original design document - these were very good - and generally wants to avoid exceptions. The one area where Sean's inputs seem to have helped were issues of context, e.g. the 'why' there were 2 usages of mesh labeling, spread into 2 parts of the design ladder."
- On the painter: "the lack of clarity even in the code, reviewed by a very capable agent, suggests that using a shared behavior within a function for 2 very different goals may not have been very helpful. Saving one function build but as a result causing process flow confusion might not have been a good choice!"
Claude's reading, to be corrected if wrong: (1) this is the GO for P3, and for P4 after it, under Q145 A (D012): new files and tests only, no window changed; Claude stops before P5, which changes windows Sean uses. (2) Detail choices are decided by the lead on the design's principles, taking the option with no exception, and recorded here as the lead's, not Sean's; Sean is asked only for context ("why") and for what the design file says stops for him. (3) The safety rules are not loosened by this: folders, deleting, git, windows on Sean's screen, writes to `Data\` or a working copy. (4) The painter's two uses become two entry functions named by purpose at P5 ("mark covers", "name lamps") over shared code, so that neither the code nor the ladder has one name for two goals; recorded as a design point, not yet built.
Affects: W029 (card #17); rule L002 in the work queue.

## D041 · 2026-12-27 15:54 ET · Sean Brennan
Sean confirmed Claude's reading of D040 as put to him at 15:51 in four points (the GO covers P3 and P4, stop before P5; detail choices are the lead's, on the design's principles, with no exception; Sean is asked only for context and for what the design file says stops for him; the safety rules stay as they are). Sean, 15:54: "The 4 interpretations are exactly right."
Affects: D040's "Claude's reading" is no longer only Claude's.

## D042 · 2026-12-27 18:17 ET (the hook's time for the click; asked 16:12) · Sean Brennan
The "working meshes" other repos such as AnimateCar3D need are meshes a person has checked, through the ladder: each vehicle is walked through the gates before others rely on it.  ← Q177 A
Why (the facts put to Sean, `Project_CarMesh3D\scratch\meshAges.log`): of the 34 library meshes, 31 were built on 2026-11-24 by older code (11 lamp names, no further-lamps table), and only the Fit has been through the ladder. Options not taken: B meshes in today's format soon, checked later (a batch rebuild); C a few named vehicles first; D the meshes are fine as they are.
Affects: the process build-out stays the whole priority, since it is what makes that walk clear. No batch rebuild. The 31 stay as they are until each is walked. The TransitConnect's regenerated script (D036) stays in `Project_CarMesh3D\scratch\AG5`, proved and not applied, until that vehicle is walked: applying it means a build, and a build today changes that mesh for reasons that have nothing to do with the script.

## D043 · 2026-12-28 07:34 ET (about; clicked in the chat) · Sean Brennan
Compute is a constraint, and P4 continues under six working changes.  ← Q179 A (W029)
The six, as put to Sean: (1) builders run as visible sessions on a model fitted to the task (Sonnet for work from a precise spec; the top model only for rulings, the pure decision functions and reviews); (2) fresh agents with short briefs instead of resuming agents with very large contexts; (3) Claude runs the long tests itself as hidden MATLAB batches, and each agent hands off after one run of its own; (4) at most two builders at a time; (5) no interim status messages; (6) a commit at each small reviewed step.
Why: the 12-27 night's work was stopped part-way through P4 by the usage limit (about 02:55 on 12-28). Sean's own words of 07:09 on 12-28 are not in this record: the session that heard them left only the paraphrase "treat compute as a constraint" in the handoff. Options not taken: B the same with builders as hidden agents; C yesterday's way (several top-model agents in parallel, resumed with full context); D discuss first.
Affects: how P4 is run from here; rule L003 in the work queue. The handoff said "seven" changes; its text lists these six.
