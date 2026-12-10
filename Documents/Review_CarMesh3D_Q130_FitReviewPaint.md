# Q130: the Fit's review paint, before and after 2026-12-08

**Question (Q130, Sean picked "Not sure: picture it", 2026-12-10):** the Fit's label edits committed on 2026-12-08 no longer hold the review paint saved before. Was dropping it intended?

**How this was made:** `Project_CarMesh3D\scratch\claudeRun_Q130_paintCompare.m`, run hidden on 2026-12-10. It reads the label edits before 12-08 from git (`56b4286`), applies their review paint to the committed mesh, and compares each face's label with the committed mesh. Nothing in the Fit's folder was written. Log: `Project_CarMesh3D\scratch\Q130_paintCompare_log.txt`.

## What the edits held

| Review paint (label edits) | Before 12-08 (git `56b4286`) | Now (committed 12-08) |
|---|---|---|
| review: painted body | 738 faces | (gone) |
| review: painted marker | 20 faces | (gone) |
| review: painted trim: "Honda H badge was glass, a leftover from testing (Sean, 2026-11-30)" | 2 faces | (gone) |
| review: painted glass | (none) | 2 faces |

The 12 scripted lamp fixes (Claude, 2026-11-24) are the same in both.

## What that changes on the mesh

Only **36 of 22,276 faces** end up with a different label; every face keeps its colour. Most of the 738 "body" faces were already body without the paint.

| Faces | Before | Now | What it means |
|---|---|---|---|
| 20 | marker lamp | headlamp | the side markers at the headlamp corners light as headlamps, not as markers |
| 14 | body | trim | small faces at the door handles |
| 2 | trim | glass | the Honda H badge on the grille is glass again (Sean fixed this on 11-30) |

The whole car, before and now, and the 36 faces in magenta (too few to see at this size):

![The Fit's labels before and after 12-08, two views each, and the faces that differ](../Images/Q130_fit_reviewPaint_beforeNow.png)

Close-ups of each spot (the faces that differ are outlined in magenta):

![Close-ups: door handles, side markers, the H badge; before (top) and now (bottom)](../Images/Q130_fit_reviewPaint_closeUps.png)

## What else follows

- The main window's first gate ("Are lamps and glass labeled?") is out of date on the committed Fit, because the labels changed after its Yes. Its automatic check also flags 4 glass faces in an odd place: the 2 badge faces are probably among them (not checked face by face).
- The V&V approval (12-08 16:50) came after the label change, so it judged the mesh as it is now.
