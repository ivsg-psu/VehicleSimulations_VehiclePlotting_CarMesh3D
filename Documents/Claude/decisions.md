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
