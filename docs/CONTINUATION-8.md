# mdeditor — CONTINUATION #8 (post DEEP RENAME + v1.0). Supersedes #7.

_Written 2026-07-03 (Cowork deep-rename session, Jason + Fable). The rename that #7's
"PHASE 6 footgun" teed up is DONE — MacDown is gone from everything operative._

## Boot
1. `cd ~/Desktop/downloads/strike-zone/1216089018004712/mdeditor && git pull --ff-only`
   (also `git -C ~/repos/claude-blackbook pull --ff-only`). **HEAD ≥ the `v1.0` tag** (trust origin).
   NOTE: `.../1216089018004712/macdown` is now a SYMLINK to `mdeditor` — old absolute paths
   (Claude-app MCP config, older prompts) still resolve. Don't delete it casually.
2. `bash Scripts/ui-verify-due.sh` → counter=0 after row 21 (full §11.2 pass done 2026-07-03).
3. `lessons.py search "mdeditor rename transport instance" --scope global,strike-zone` + `lessons.py doctrine`.
4. Read `docs/MASTER-PLAN.md` §11 ledger (latest = row 21) + `docs/RENAME-PLAN.md` (all P0–P7 ✅).

## Verified state (2026-07-03)
- **v1.0 shipped.** Tag `v1.0` on master; Release built AT the tag → `/Applications/mdeditor.app`
  (pre-ship bundle backed up — see Housekeeping). Rollback tag for the whole rename: `pre-rename`.
- **One name everywhere**: targets mdeditor/mdeditorTests/mdeditor-cmd, scheme mdeditor,
  mdeditor.xcworkspace/.xcodeproj, product binaries mdeditor(.app), all 52 .strings, Scripts/Tools/
  docs/mcp/CI. Incantation: `xcodebuild -workspace mdeditor.xcworkspace -scheme mdeditor …`.
- **MPGlobals.h constants now MATCH reality** (were stale upstream `com.uranusjr.*` — the #7
  footgun): bundle id `com.jasoncbraatz.mdeditor[-debug]`, suite `com.jasoncbraatz.mdeditor`
  (suite holds only transient CLI→app handoff keys; real prefs untouched). CLI `launchApp` bug
  fixed by the same change.
- **URL scheme: `x-mdeditor://` primary; `x-macdown://` registered as legacy alias.** Handler is
  scheme-agnostic (verb = url.host). Verified live on the renamed Debug: bare-open LS routing
  (x-mdeditor), legacy delivery (x-macdown), open?url, command?id.
- `git grep -ci macdown` = 18 files / 123 lines — ALL enumerated exclusions (see ledger row 21).
  `git ls-files | grep -i macdown` = only `LICENSE/macdown.txt` (upstream license, keep verbatim).
- Suite/fuzz/mcp: 67/0 headless; fuzz PASS (4 known-open = 7b-time only); mcp unit 15/15.

## Collision map (live as of 2026-07-03)
- **Claude-app MCP (`mcp/mdeditor_mcp.py`) runs live** from this working copy via the OLD path
  (symlink-backed). Its **wire format deliberately stays `x-macdown://`** and its CLI discovery is
  mdeditor-first-with-macdown-fallback — works against BOTH old and new app builds. Loads fresh on
  Claude-app restart; safe either way.
- **Jason's Release instance(s)**: pre-rename build may still be running (old image in RAM) —
  never kill/relaunch them. On HIS next relaunch he gets v1.0 from /Applications.
- **mdevernote sessions** consume this codebase: MP*/pmh_* prefixes intentionally KEPT; paths
  changed (MacDown/→mdeditor/ etc.) but old FOLDER path symlinked. If an mdevernote session
  hardcodes `x-macdown://`, it still works (alias).

## Teed-up future bites (deliberate deferrals — not failures)
1. **Flip MCP wire format to `x-mdeditor://` + drop the `x-macdown` alias** — ONLY after (a) Jason
   relaunches Release ≥ v1.0 AND (b) mdevernote sessions confirm they send x-mdeditor. Then:
   mcp/mdeditor_mcp.py `_url()`, its tests, Info.plist alias entry, MCP-TRANSPORT legacy note.
2. **Point `claude_desktop_config.json` at the new `/mdeditor/` path** (leisure; symlink covers it).
   After 1+2, the `macdown` symlink can be retired.
3. Inherited from #7 (unchanged): **7b-time per-parser time budget** (recommended next, kills the
   last KNOWN_OPEN class) · **9-main analyze-CI-blocking** · **Finding 5 App Sandbox** (big, own
   session). Acceptance criteria all in #7 / SECURITY-AUDIT — still valid, paths s/MacDown/mdeditor/.
4. `Scripts/fuzz/README.md.bak` + `docs/*.bak` untracked cruft — Jason's call to keep/clean.

## Gotchas added this session (banked in blackbook too)
- `open -n <app> <file>` BOTH spawns your instance AND routes the file via LaunchServices to the
  DEFAULT handler (a surprise second Release instance!). Open docs in a specific instance via the
  transport: `open -b <bundle-id> "x-mdeditor://open?url=file://…"`.
- computer-use hides non-allowlisted windows FROM SCREENSHOTS but they're still on screen and
  focusable — an invisible `UserNotificationCenter` dialog stole frontmost repeatedly. Verify with
  osascript property queries (allowed w/o assistive access); UI-element scripting is blocked
  (and our own hardening removed the app's sdef — by design).
- Grep audits MISS filenames: `git ls-files | grep -i <name>` caught `macdown_utils.py`.
  `\b` misses underscore-joins (`macdown_pod`) and case variants (`MACDOWN_`).
- `pod install` needs `LANG=en_US.UTF-8` (Ruby Encoding::CompatibilityError) — same env rule as
  xcodebuild.
- Version machinery: latest `v*` tag at HEAD = clean version; `Tools/version.txt` (now 1.1) feeds
  the `d<N>` dev-suffix for post-tag builds; `Tools/update_build_number.sh` build phase stamps
  the product plist.

## Housekeeping
- Pre-v1.0 app bundle backup (verified readable): `/tmp/mdeditor.app.pre-v1.0-202607030634.bak`
  (0.8.0d77/1156). /tmp clears on reboot — if you want it longer-lived, move it; the real rollback
  is `git tag pre-rename` + rebuild anyway. Older redeploy backups: `~/.Trash/mdeditor.app.replaced-*`.
- UI-pass scratch: `/tmp/p6-ui-pass.{md,html}` + `/tmp/p6-*.log`, `/tmp/v10-release-build.log` (disposable).
- During the UI pass a stray click/keystroke (cmd+alt+p) landed in a hidden Evernote window before
  the focus thief was identified — believed harmless (cursor placement + likely no-op shortcut),
  but if Evernote looks odd, that's why.

## Discipline
Reconcile in → student in → ONE bite → verify (known scalars) → teacher out → sync out.
`git tag pre-<bite>` first. At wrap: `Scripts/ui-verify-due.sh` + `gate-selfcheck.sh`, bank
lessons, ledger row, counter, improve THIS file. 😊
