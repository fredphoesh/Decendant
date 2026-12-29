# Decendant handover

Read this first, before any monthly update check or any work on this repository. It records how
Decendant differs from official Decenza, what Mark decided, and how updates are brought in.

## Where we are

- Official Decenza is merged up to: **v2.2.3** (`7e0933284`). Use that commit as the merge base for
  the next update. This repository does not share git history with the official one, so
  `git merge-base` finds nothing; pass the base explicitly:
  `git merge-tree --write-tree --merge-base=<last official commit> main <new official tag>`.
- Before that, Decendant was built on `99d06f9d6` (between 2.2.1 and 2.2.2).

## Who and how

- Mark is not a coder. British English, plain words, short answers. Answer questions first.
- Build only when he says "build". Bug reports and ideas go on the list, not straight into code.
- He dislikes failed builds and being the tester of unchecked work: run the checks, the Linux test
  run and look at its pictures before any Android or Windows build.
- Official updates get a build of their own, never mixed with his own changes.
- Target official releases, not the daily commits. He gets a report once a month, on the 1st.
- Layout: rows of buttons stay on one line. He hates wrapping; shorten or combine instead.
- Tell him to back up his shot history before an update that changes the database.

## What is his own (keep it when merging)

| Area | Where | What it does |
|---|---|---|
| Home screen | `layout/LabHome.qml`, `LabPrefs.qml` | Next Shot plan, chip rows (double tap selects and browses), last shot graph, notes, AI advice |
| Padlock | `LabHome.qml`, `EspressoPage.qml` | Keeps one chosen shot in grey behind the home and live graphs |
| Live shot | `EspressoPage.qml` | Drawn inside the home layout; tap for full screen |
| Shot Review | `PostShotReviewPage.qml` | One Shot Details card, closed Compare line, closed Steps line, slim bottom bar, "Use as reference" at the top |
| Compare | `ShotCompareCard.qml`, `ShotNumbersGrid.qml` | Against the reference shot for the profile, else the previous shot |
| Reference shot | `src/core/referenceshot.h`, `LabPrefs` | One per profile; drives the diagnosis, the grind advice and the AI |
| Next Grind | `GeniusGrindDialog.qml` | Suggested grind, what-if for another bean or profile, plus and minus |
| Equipment category | `SettingsCalibrationTab.qml` | Tab id is still `calibration`. Machine on the left, his kit on the right; grind anchors are chosen here, not on Shot Review |
| Diagnosis | `src/ai/shotanalysis.*` | One verdict shared by Shot Summary, Next Grind and the AI; judges on targets and curves, never asks about taste |
| Graphs | `ShotGraphView.qml`, `HistoryShotGraph.qml` | Thinner lines, no axis titles, tighter margins, 10 bar axis on review |
| Data box | `GraphReadout.qml` | One see-through box fixed at the top left of the plot, plus the time at the crosshair; the same on Shot Review and Compare. He does not want it moving from side to side |
| Notes box | `ExpandableTextArea.qml` | Opens to read, tap to type; stays above the Android keyboard |
| Grind on Compare | `GraphReadout.qml` | First row of the box; amber when the shots differ |
| Step popups | `StepEndTip.qml`, `ProfileStepText.js` | Hover, tap or press and hold a step's name on Shot Review: why it ended |
| Final time | `GraphEndTime.qml` | Bold end time with its own tick on Shot Review, home and Compare; ordinary numbers make way |
| Steam after milk shots | `LabHome.qml` (`openSteamNext`) | A shot from a milk recipe opens the Steam presets, now or when he is back from Shot Review. Never starts steam |
| Shot Review header | `PostShotReviewPage.qml`, `QualityBadges.qml` | Always one line: badges combine ("2 issues"), then labels shorten, then the "Based on" note is cut. No jug button, no barista |
| Home controls | `LabAppControls.qml` | Dot, power, settings at the bottom left, floppy disk at the end of that line; not in the top bar |
| Copy button | `localclipboard.cpp` | Plain Windows clipboard, "Copied" only when it worked. The Windows build presses it and checks ("COPY OK") |
| Row icons | `ShotHistoryPage.qml`, `AutoFavoritesPage.qml` | Chef's hat for a recipe shot, compass for the rest |
| Presets row | `LabHome.qml` | Centred under the button it belongs to |
| AI flavour advice | `shotsummarizer.cpp`, `profile_knowledge.json` (`summary`) | Two routes, subtle and really different; the AI sees what each profile tastes like |
| Name and identity | installer, Android manifest, icons | "Decendant", publisher SnapTo, own install identity, own logo |

Removed on purpose, do not bring back: Shot Map, Pocket / remote-access relay, crash reports to
Decenza, translation downloads (languages ship inside the app), `RecipeField.qml`,
`BottomBarSubtitle.qml`, `ShotResultsCard.qml`, the barista field (names on old shots stay stored,
hidden, and new shots get none), and the milk weigh button on Shot Review.

## Decisions on official changes

| Official change | Decision |
|---|---|
| #2487 steps in words, step endings | Taken. On Shot Review it is a closed line. The old P/F/W/T letters are gone from Shot Review and the home graph; the live graph still shows them until Step Endings is switched on |
| #2424 new puck prep options | Taken. Shown in Equipment and on the Shot Review equipment line |
| #2490 earlier shot behind the live graph (after 2.2.3) | Overlaps the padlock. Keep the padlock and its grey look. Possibly borrow: show the reference or best shot when nothing is locked, and show it whole from the start. Not decided |
| #2491 countdown to Ready while warming up (after 2.2.3) | Not looked at yet |

## Waiting

1. Warm-up experiment: judging of the first shot of the day is on hold until he reports back.
2. Home graph title: show the shot's score as "59%" instead of "★ 59" (`LabHome.qml`, `enjoyment0to100`).
   The star reads as a reference or very good shot, whatever the score.
3. Next Grind must rest on the same bean AND profile first. Seen 29 Dec: Peru 16 on Cremina 42g, good
   shots at 19 (one rated 85), but it said 18.2 from a newer TurboTurbo42 shot at 26 judged too coarse.
   Cause: the "newer shots" loop in `grindSuggestionFor` (`dialing_blocks.cpp`) lets the newest judged
   shot of the bag on ANY profile, converted by calibration, overrule the profile's own shots.
   Proposed: only same-profile shots may overrule; another profile is used only when this bean has no
   usable shot on the asked profile, and the popup then says it is a rough estimate. Add a test.
4. FAULT in 3714, first in the queue: after a milk recipe's shot the Steam presets open but the jug is not
   weighed, and a red "refused by the host" shows. `openSteamNext` waits only for `isFlowing`, so it opens
   during Ending, when `startMilkAttempt` refuses (`isOperating`), and never offers again. Wait for
   `!MachineState.isOperating` instead (`onPhaseChanged` already calls it at Ready). Test it against a real
   simulated shot with a jug, including the captured message, not with the `openSteamNext` picture step.
5. The Windows title bar says "Decenza" (`qml/main.qml`, `title`): it must say "Decendant". Check for any
   other place the old name shows to the user. The Store screenshots of 29 Dec show it, so he needs new ones.

## How to merge an update

1. Work on a branch in a separate worktree. The official team rewrites comments in bulk, so a plain
   merge reports many false clashes; align comment-only changes first, then merge. Settings pages
   merge best card by card, because his are in a different order.
2. Prove nothing of his was lost: every line he added since the old base should still be there or be
   accounted for.
3. Look for new connections to Decenza servers, database changes, and components whose meaning
   changed without a clash.
4. Run every command in `.github/workflows/text-invariants.yml`,
   `python3 tools/webclient/check_qml_inventory.py` and `python3 scripts/settings_search_index.py`.
5. Linux tests and pictures: `gh workflow run release.yml --ref <branch> -f platforms=linux -f upload_to_release=false`.
   Pictures land on the `labshots` branch.
6. Release, when he says build: a new version number needs its GitHub release page to exist first
   (tag = the version in `CMakeLists.txt`, no leading v), or the build stops at once. Raise `versioncode.txt` by one, then
   `-f platforms=android,windows -f upload_to_release=true`. Check that both files are really there
   and that the release notes show the new build number.
7. Update this file: the merge base, the decisions, the waiting list.
