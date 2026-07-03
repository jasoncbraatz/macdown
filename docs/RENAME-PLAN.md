# RENAME-PLAN — deep rename MacDown → mdeditor (one session, phase-gated)

_Scoped 2026-07-02 (Cowork, Jason + Fable): 1,073 occurrences / 176 files / 507 tracked
paths / 3 Xcode targets / 52 .strings files. Remote is ALREADY `jasoncbraatz/mdeditor.git`;
bundle ids + display name already `mdeditor` — this plan finishes the half-done rename so
one name exists everywhere. Personal app; not shipped publicly._

## Locked decisions (don't relitigate mid-session)
1. **KEEP `MP*` class prefixes and `pmh_*` parser symbols.** The confusion target is the
   word "MacDown", not identifier prefixes; renaming hundreds of classes = churn + regression
   risk + breaks the mdevernote consumers for zero clarity gain.
2. **KEEP upstream attribution**: `LICENSE` keeps its MacDown/uranusjr text verbatim (it's
   the license); add/keep a one-line FORK-ORIGIN note in README ("forked from MacDown by
   Tzu-ping Chung"). These files are the EXCLUSION LIST for the sweep.
3. Targets: `MacDown`→`mdeditor`, `MacDownTests`→`mdeditorTests`, `macdown-cmd`→`mdeditor-cmd`.
   Scheme, product name, workspace, and `.xcodeproj` bundle all follow.
4. Dead upstream URLs (`macdown.uranusjr.com`, upstream GitHub links) in strings/help →
   point at `github.com/jasoncbraatz/mdeditor` or delete the link.
5. Localizations (52 `.strings`): straight textual `MacDown`→`mdeditor` (personal app;
   no ceremony).
6. **Local folder rename is the LAST phase and optional-deferrable**: absolute paths into
   `.../strike-zone/1216089018004712/macdown/` are baked into the Claude-app MCP config
   (`mcp/mdeditor_mcp.py`), CONTINUATION-7, and possibly mdevernote session prompts.
   Strategy: `mv macdown mdeditor && ln -s mdeditor macdown` (symlink keeps every old
   pointer alive), then update the MCP config path + docs at leisure. If time is short,
   SKIP — a folder name is the least-confusing residue.
7. Git history preserved via `git mv` (no re-add).

## Phases (verify at every gate; do them IN ORDER)
- **P0 — Undo path**: `git tag pre-rename && git push --tags`. Confirm clean tree, tests 67/0 baseline, `Scripts/fuzz/run.sh` PASS baseline. Note: counter=4 → the §11.2 UI pass is DUE and lands naturally at P6.
- **P1 — Xcode plumbing (the fiddly core, smallest possible diff)**: rename targets/scheme/
  product/workspace/xcodeproj. Prefer Xcode's own Refactor→Rename on darwin if driving the
  UI; otherwise careful `sed` on `project.pbxproj` (78 hits) + `git mv` the `.xcodeproj`/
  `.xcworkspace` bundles + shared schemes + `Podfile` targets (then `pod install`).
  GATE: full build + 67/0 tests with the NEW incantation
  (`-workspace mdeditor.xcworkspace -scheme mdeditor`).
- **P2 — Tree rename**: `git mv MacDown mdeditor && git mv MacDownTests mdeditorTests &&
  git mv macdown-cmd mdeditor-cmd`; fix pbxproj path references. GATE: build + tests again.
- **P3 — Content sweep (code)**: `git grep -l MacDown` within source dirs → replace in
  comments/strings/headers, honoring the exclusion list (LICENSE, FORK-ORIGIN). Watch
  Info.plist keys, entitlements filenames, `.pch`, asset catalog names.
- **P4 — Scripts + docs sweep**: `Scripts/` (8 files — fuzz build.sh/run.sh reference paths
  + scheme!), `Tools/`, `docs/` (MASTER-PLAN/SECURITY-AUDIT/CONTINUATION-7 build
  incantations), `mcp/` (4 files), README. GATE: `Scripts/fuzz/build.sh && run.sh` PASS.
- **P5 — Localizations**: sed the 52 `.strings` (mind UTF-16 encoded ones — check with
  `file`; convert or use `iconv`-aware replace).
- **P6 — Full verification**: build Release + Debug, 67/0, fuzz PASS, `git grep -i macdown`
  returns ONLY the exclusion list, **§11.2 full-UI pass** (due anyway — counter=4) on the
  renamed Debug build, ledger row + counter reset.
- **P7 (optional) — Folder + config**: symlink strategy per decision 6; redeploy Release to
  `/Applications/mdeditor.app` from the renamed tree (back up bundle first).

## Collision map (unchanged from CONTINUATION-7 — read it)
mdevernote sessions consume this codebase (path + symbol stability matters — hence MP*
stays); `mcp/mdeditor_mcp.py` runs live in Jason's Claude app FROM this working copy
(folder rename = phase LAST + symlink); Jason's Release instances: never touch.

## Verification scalars (not vibes)
`git grep -ci macdown` == exclusion-list count only · tests 67/0 · fuzz PASS 4-known-open
(7b-time) 0-new · Release builds · UI pass GREEN · app still opens Jason's real .md files.

---

## ✅ EXECUTED 2026-07-03 — ALL PHASES P0–P7 COMPLETE (incl. optional P7 folder+symlink+Release redeploy). Verification scalars all met; see MASTER-PLAN §11 ledger row 21. Rollback: tag `pre-rename`. Ship: tag `v1.0`.
