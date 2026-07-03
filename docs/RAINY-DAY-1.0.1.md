# RAINY-DAY: mdeditor v1.0.1 — upstream hardcore-bug harvest (scoped 2026-07-03)

_Curated from MacDownApp/macdown's 95 open bug-labeled issues + open PRs (upstream dormant
since ~2020; several 2020–2026 PRs contain unmerged FIXES we can cherry-pick fork-and-own).
Nice-to-have features deliberately EXCLUDED per Jason. This is a menu, not a contract:
pick bites until the session is comfortably sized; verify-first, fix second._

## Boot (same ritual as CONTINUATION-8)
`cd ~/Desktop/downloads/strike-zone/1216089018004712/mdeditor && git pull --ff-only` ·
blackbook pull + `lessons.py search "mdeditor 1.0.1 upstream bugs" --scope global,strike-zone` ·
read docs/CONTINUATION-8.md (collision map: live MCP, running Release, mdevernote) ·
`git tag pre-1.0.1` FIRST · gates: `Scripts/test.sh` 67/0 + `Scripts/fuzz/run.sh` PASS.

## Discipline for THIS list
1. **Verify-first**: each entry gets a repro attempt on v1.0 (macOS 26/AS). Many are 2014–2019
   reports — some died of natural causes. A verified-dead bug = close it in this table (that IS
   progress; update this file).
2. One bug = one commit = test-or-harness-entry + gate. Cherry-picked PR = fork-and-own
   (fetch the PR branch from MacDownApp/macdown, adapt names — remember EVERYTHING is renamed).
3. `gh` footgun: bare `gh` in this repo resolves to UPSTREAM (remote `upstream` exists). Always
   pass `--repo`. Upstream issue/PR numbers below are MacDownApp/macdown's.
4. Ship exit: version bump = tag `v1.0.1` at final commit (machinery: latest v* tag at HEAD;
   Tools/version.txt stays 1.1 for dev-suffix), rebuild Release, backup + redeploy per
   CONTINUATION-8 Housekeeping pattern, ledger row, counter++.

## CLASS A — crash / hang / data-integrity (do these first)
| upstream # | what | applicability notes |
|---|---|---|
| 1012 | Several unmatched `[`/`]` → 100% CPU | SAME family as our KNOWN_OPEN 7b-time fuzz class. Doing the **7b-time per-parser time budget** (CONTINUATION-8 bite #3, acceptance in CONTINUATION-7 §bite-1) likely closes BOTH. Highest-value single fix. |
| 735 | Editing breaks hard links | Classic NSDocument atomic-save inode swap. Data-integrity. Repro: `ln` a file, edit+save, compare inodes. Fix direction: NSDocument save-in-place options. |
| 608/636/609 | Hang on save / beachball during save / cancel-save hang | Save path unchanged since upstream. Repro w/ slow volume + large doc. May share one root cause. |
| 788 | Large file → editor white screen | Repro: generate 5–20MB .md (fuzz generate_corpus.py can help). pmh highlighter perf — ties to upstream #20 (25s highlight startup). |
| 263 | Close-without-saving hangs app | Quick repro; likely ancient sheet-handling — verify then fix or declare dead. |
| 464 | Exception restoring document version | Versions browser path. Repro: save several versions, Browse All Versions, restore. |
| 1045 | Autosave problem (loses edits on quit w/o save prompt) | Overlaps 498. Verify against modern NSDocument autosave defaults. |
| 112 | UTF-16 surrogate-pair handling promise | Feed emoji/astral-plane corpus through hoedown+pmh — our fuzz harness makes this cheap. Corruption class. |

## CLASS B — rendering correctness (hoedown/pmh unchanged → almost certainly still live)
| upstream # | what |
|---|---|
| 903 | Ordered-list index wrong in specific nesting |
| 640 | Multiple adjacent lists render incorrectly |
| 860 | Separate quotes merge into one blockquote |
| 781 | Emails with underscores mangle |
| 802 | Syntax combo makes text disappear |
| 650 | Markup parsed inside HTML comments |
| 489 | `$` in plain text trips MathJax |
| 322 | Fenced codeblock requires preceding blank line |
| 107 | `#` after `-` highlights as title in editor (pmh, not hoedown) |
| 892 | Code-block indentation not respected |
_Method: each = a 5-line .md repro file → keep as regression fixtures in mdeditorTests
(MPRendererTests-style round-trip on currentHtml). Fix in hoedown/pmh via Podfile post_install
patch (finding-8 pattern) or pmh dual-patch rule (artifact + greg source)._

## CLASS C — unmerged upstream PRs that FIX open bugs (cherry-pick candidates)
| PR | fixes | note |
|---|---|---|
| 1176 | #307/#817 export/print before preview rendered | small, surgical |
| 1216 | #1057/#1104 preview flicker (double-webview swap) | bigger; compare w/ 1288 + 1362 (2026!) — pick ONE approach |
| 1288 / 1362 | #1104 flicker (lighter touches) | evaluate vs 1216 |
| 1363 | #374 + PDF/print double-margins | 2026 PR, likely clean |
| 1175 | split-view divider wrong at init | trivial |
_All pre-rename names — adapt paths (MacDown/→mdeditor/ etc.). Diff first: `gh pr diff <n> --repo MacDownApp/macdown`._

## Explicitly EXCLUDED (and why)
Sparkle/updates (#499 #683 #304 #588 — Sparkle REMOVED); build-era (#1051 #1072 — we build green
on Xcode 26); i18n text (#1004 #890); Mermaid/Graphviz version refreshes (#1157 #1138 #1165 #1252 —
dependency modernization = separate effort); enhancements wearing bug labels (#630 auto-reload,
#658 nested-sublist SUPPORT, #611 #591 #457 highlighting wishes, #535 MathJax multiline);
ancient-macOS-specific (#286 classic scrollbars, #409 10.11β, #820 10.13β) — spot-check only if bored.

## Exit
Ledger row in MASTER-PLAN §11 (counter++), lessons banked, CONTINUATION-9 supersedes 8,
tag v1.0.1 → Release rebuild → backup → /Applications. Improve THIS file for the next rainy day.
