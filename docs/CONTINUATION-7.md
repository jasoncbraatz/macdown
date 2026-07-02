# mdeditor — CONTINUATION #7 (post 7c + 9a + Release redeploy). Supersedes #6.

_Written 2026-07-02 (Cowork forensic pass, Jason + Fable). Handoff #6 was stale the
moment it was pasted: two Strike-Zone workers landed rows 18-19 after it was written._

## Boot
1. `cd ~/Desktop/downloads/strike-zone/1216089018004712/macdown && git pull --ff-only`
   (also `git -C ~/repos/claude-blackbook pull --ff-only`). **HEAD should be ≥ `2d1914b`** (or later — trust origin, not this doc).
2. `bash Scripts/ui-verify-due.sh` → counter=3 after row 20; **at 4 the §11.2 full-UI pass is MANDATORY** — the next code-landing session should plan for it.
3. `lessons.py search "mdeditor 7b-time analyze app-sandbox fuzz timeout" --scope global,strike-zone` + `lessons.py doctrine`.
4. Read `docs/SECURITY-AUDIT.md` §7/§9 + `docs/MASTER-PLAN.md` §11 ledger (latest = row 20) + `Scripts/fuzz/README.md`.

## Verified state (2026-07-02 read-back — not self-report)
- **Jason's ship bar: MET.** Bugs fixed, security crash-class closed, builds clean, `/Applications/mdeditor.app` = Release build 1156 / 0.8.0d77 (verified via `defaults read`), carrying: Sparkle removed, XSS 3-layer, ATS/plist hardening, Hardened Runtime, CVE-2014-2525, 7a cap, 7b-heap grow-guard, 7b-stack `PMH_NESTING_CAP=12`, 7c `MDEDITOR_YAML_MAX_DEPTH=100`.
- Findings: 1 MITIGATED · 2/3/4/8 DONE · 5 App Sandbox OPEN (Hardened Runtime done) · 6 guarded · **7a/7b-heap/7b-stack/7c ALL LANDED — crash class fully closed** · 7b-time OPEN (4 KNOWN_OPEN files) · 9a timeout LANDED / **9-main analyze-CI-blocking OPEN**.
- `run.sh` PASS (4 known-open = 7b-time class only); headless 67/0; repo == origin @ `2d1914b`.
- NOTE: any long-running mdeditor UI instance may predate the redeploy (old build in RAM). Relaunch to run 1156.

## Remaining bites (explicit acceptance criteria — pick ONE)
1. **7b-time per-parser time-budget guard (recommended next).** Kills the last KNOWN_OPEN class. Approach: a wall-clock budget checked inside the parse loops (same fork-and-own dual-patch rule: artifact + head/emitter), refusing the block/file like the nesting cap does — NOT a thread kill. ACCEPTANCE: all 4 KNOWN_OPEN files complete-or-refuse < FUZZ_TIMEOUT_S; move them out of KNOWN_OPEN; `run.sh` PASS with **0 known-open**; 67/0 tests; normal corpus parses unchanged; UI stays responsive on `backtick_runs.md`. `git tag pre-7b-time` first.
2. **9-main: `xcodebuild analyze` CI-blocking + run.sh as a push gate.** Wire both into the pre-push hook (keep `PRE_PUSH_SKIP=1` escape for docs-only). ACCEPTANCE: a clean tree pushes; an injected analyzer warning or fuzz regression blocks; document runtimes in the hook comment.
3. **Finding 5: App Sandbox (BIG — own session).** Entitlements: `app-sandbox` + `user-selected read-write`; expect breakage in recent-files, relative-path image previews, export save panels. ACCEPTANCE: open/edit/save/preview/export all work sandboxed (full §11.2 UI pass — conveniently the counter will be due); ledger row + rollback tag.

## Collision map (LOOK BEFORE LEAPING — live as of 2026-07-02)
- **mdevernote** is being built in other sessions FROM this codebase (`~/Desktop/downloads/mdevernote.app`, `.mdevernote`, multiple strike-zone tasks reference mdeditor). Do not rename public APIs/paths casually; push only tested commits — downstream copies inherit your bugs.
- **`mcp/mdeditor_mcp.py` runs INSIDE Jason's Claude app from THIS working copy** (two live processes observed). Don't break `mcp/` paths; changes there load on Claude-app restart.
- Jason's Release instances may be open with unsaved work — never kill/relaunch them; UI passes use a Debug build via a separate `open -n` (§6 gotchas).

## Gotchas already paid for (§9 LUT + blackbook — sample, don't re-derive)
- `pmh_parser.c` is GENERATED — patch artifact AND source (`pmh_parser_head.c` / `greg/compile.c`) or `make` reverts it.
- Fuzz: time the parse, size the harness stack to production (512KB), `perl -e 'alarm N; exec @ARGV'` = macOS timeout.
- Long jobs over SSH: `nohup ... &` + poll; judge xcodebuild by `** TEST SUCCEEDED **`, not wall-time. Never run fuzz build/`sample`/`spindump` concurrently with `xcodebuild test`.
- Build incantation: `export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8; xcodebuild -workspace MacDown.xcworkspace -scheme MacDown -configuration Debug -derivedDataPath build/ddata CODE_SIGNING_ALLOWED=NO test`.
- zsh doesn't word-split unquoted vars; `ssh_read_file` ignores offset (use `sed -n 'A,Bp'`); Pods patched via `Podfile post_install` ONLY.
- Worker self-reports about deployments need read-backs from the target system (2026-07-02 lesson — this very doc exists because #6 went stale unnoticed).

## Housekeeping
- G-T#44 n8n-spine crontab drift — unrelated to mdeditor; refresh via `sz-crontab-snapshot.sh --commit` when on the box.
- `~/.Trash/mdeditor.app.replaced-*` + `/tmp/mdeditor.app.pre-*.bak` hold the pre-redeploy bundle (rollback for the install).

## Discipline
Reconcile in → student in → ONE bite → verify (known scalars, not vibes) → teacher out →
sync out. `git tag pre-<bite>` first. At wrap: `Scripts/ui-verify-due.sh` + `gate-selfcheck.sh`,
bank lessons, add your §11 ledger row, increment the counter, and improve THIS file. 😊
