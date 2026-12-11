# W007: the colour of "glass in an odd place" (Q136)

**Question (Q136, for Sean):** in the Validate Import pictures, how should glass in an odd place be drawn, so it stands out and cannot be taken for a lamp? Sean asked on 2026-11-30 for "the brightest red possible", with care, because tail and brake lamps are red too.

**Today:** odd glass is drawn orange, `[1 0.45 0]` (`fcn_CarMesh3D_assess_lampsAndGlass`, lines 197 and 201).

**How this was made:** `Project_CarMesh3D\scratch\claudeRun_W007_sheet.m`, run hidden on 2026-12-11. It draws a demo copy of the Fit the way the gate does: glass and lamps in their label colours, everything else gray. The Fit has no odd glass, so a patch of 191 body faces below the right tail lamp stands in for it. They are drawn see-through (glass is drawn at 60%), in each candidate colour. Real odd glass is usually a few faces; the patch is large so the colours can be compared. Nothing in the Fit's folder was written.

## The candidates

![The Fit from the rear right, with a patch below the right tail lamp drawn as odd glass in three candidate colours, and a close-up of each](../Images/W007_oddGlass_candidates.png)

## How close each is to a lamp's colour

The colour difference (CIE76 ΔE, in Lab) between each candidate and the nearest label colours of `fcn_CarMesh3D_lampTypes`. Below about 10, two colours are easy to confuse in a small patch.

| Candidate | Nearest label colour | ΔE | Next nearest | ΔE |
|---|---|---|---|---|
| Pure red `[1 0 0]` (A, B) | Tail/brake lamp `[0.90 0 0]` | **9.6** | School bus lamp, red `[0.70 0.10 0.10]` | 37.0 |
| Today's orange `[1 0.45 0]` (C) | Turn-signal lamp `[1 0.50 0]` | **6.7** | Identification lamp `[0.80 0.40 0]` | 19.6 |

Both colours on their own sit close to a lamp colour: pure red to the tail/brake lamps (as Sean expected), and today's orange to the turn signals (closer still).

## What each option leads to

- **A: pure red, outlined in black (recommended).** The brightest red, plus a second cue that no lamp has: black edges on each odd face. It stands apart from a red tail lamp by its outline, not by colour alone, so it also works for people who see red and orange poorly. Change: the colour in two lines, plus one outline drawn over the odd faces in the same picture.
- **B: pure red.** What Sean first asked for. Clearest on a gray body; next to a red tail lamp only 9.6 ΔE apart.
- **C: today's orange.** No change; 6.7 ΔE from the turn-signal label.

## Seen while making this

On the Fit, the tail lamps show lilac rather than red in these pictures: each lamp's clear cover is glass, drawn see-through light blue over the red lamp. So on the Fit, red odd glass would not sit next to a strong red. A vehicle whose tail lamps have no glass cover would show them full red.
