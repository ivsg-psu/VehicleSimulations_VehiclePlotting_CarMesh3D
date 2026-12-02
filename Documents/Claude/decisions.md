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
