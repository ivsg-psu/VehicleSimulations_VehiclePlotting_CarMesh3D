# Handoff — 2026-12-11 03:08 ET   (Claude Code session, Opus 5.5)
Was doing: Sean away (02:53): "run all W items that would not require Sean's input ... switch to a different W" on any question or block.
Branch: `claude/2026-12-14-session` (made 2026-12-14 18:28 from `origin/main` at `71a970f`, `--no-track`). The 12-11 branch was merged by Sean as PR #6 (`71a970f`, W022 and the 12-11 records).
Since the last handoff (12-08): W013, W014, W018 built, tested, deployed and merged (PR #4, `63528b9`); released as CarMesh3D_2026_12_10_alpha (W019, for AnimateCar3D); release zips leave out Claude's files (W021, `.gitattributes`, PR #5, `9f1f062`, release CarMesh3D_2026_12_11_alpha); session marker 🥅 (W020). Kit survey (W064) and W078 answered.
This run (02:53-): W022 built in `scratch\shell_dev` (Wire the lamps judged by the lamp units its file names; backups `.bak_0310`; design note in `shell_dev\docs`), main's test PASS 03:08 from shell_dev (678 s; log `scratch\W022_tests_log.txt`). W011: `how_we_work.md` put on `delete_ready.txt`. W007: comparison sheet + Q136 posted. W010/B001: not reproduced on the Fit (probes `scratch\claudeRun_B001_probe*.m`). W023 (new): the Fit's built mesh has 126 rear faces pointing in; cause of 6 found (flips replayed before the overlay lift); fix A/B/C for Sean. W009: cause found (the painter regroups paint by label on Save); options A/B/C for Sean.
Running now: nothing.
Next step: W022 deployed 2026-12-14 09:49 (Sean: "Yes, deploy W022") and its test PASS against the repo 09:57; merged as PR #6 (Sean, 2026-12-14 18:27). Next: Sean's answers to the open questions. `tools\zz_deploy_shell.m` now ignores line endings (git's checkout writes CRLF, `shell_dev` LF).
Open questions: Q136 (odd-glass colour), Q123, Q124, Q120; to ask when Sean is back: W009 A/B/C, W023 A/B/C, B001 (does he still see red arch faces?), W006.
Waiting on the user: T116, T115, T114b, T113, T112, T111, T110.
Gotchas found this session: a time written before reading the clock was off by 20-30 min (fixed); the `git archive` zip check (W021) is the way to see what a release carries.
Commit message ready: not yet (nothing new to commit since PR #6 but this handoff).
