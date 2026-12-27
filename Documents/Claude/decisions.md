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
