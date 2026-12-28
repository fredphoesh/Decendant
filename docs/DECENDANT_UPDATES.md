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
| Name and identity | installer, Android manifest, icons | "Decendant", publisher SnapTo, own install identity, own logo |

Removed on purpose, do not bring back: Shot Map, Pocket / remote-access relay, crash reports to
Decenza, translation downloads (languages ship inside the app), `RecipeField.qml`,
`BottomBarSubtitle.qml`, `ShotResultsCard.qml`.

## Decisions on official changes

| Official change | Decision |
|---|---|
| #2487 steps in words, step endings | Taken. On Shot Review it is a closed line. The old P/F/W/T letters are gone from Shot Review and the home graph; the live graph still shows them until Step Endings is switched on |
| #2424 new puck prep options | Taken. Shown in Equipment and on the Shot Review equipment line |
| #2490 earlier shot behind the live graph (after 2.2.3) | Overlaps the padlock. Keep the padlock and its grey look. Possibly borrow: show the reference or best shot when nothing is locked, and show it whole from the start. Not decided |
| #2491 countdown to Ready while warming up (after 2.2.3) | Not looked at yet |

## Waiting

1. Compare Shots: grind for each shot as the first row of the data box, above P F T W WF.
2. Shot Review: a popup on each step name saying what ended the step. Hover with a mouse; on a
   tablet, tap or press and hold (being agreed; he also suggested a tiny "i").
3. Remove the barista line. He sees no point in it: these machines belong to individuals.
4. Shot Review, home and Compare graphs (on Compare, the longest shot): the shot's final time (e.g. 61.3) at the right end of the time axis, bold and
   white with its own tick. Drop any ordinary number too close to it; the final time always stays.
5. Home AI box, floppy disk button (fails on his Windows PC; tablet not reported): tapping it must put the text on the clipboard at once. It said
   to, but he had to go through Share. Only show "Copied" when the text is really there.
6. AI advice: when he asks for a different flavour (e.g. fruitier), give both routes every time.
   Open with one line saying there are two options and what they are, then the detail of each.
   Subtle: a small grind change on the current profile. Really different: one or two named profiles
   (his examples: TurboTurbo, Rao Allonge) with the reason, starting grind, dose and yield. The
   profile list the AI sees must say what each tastes like and which roasts it suits. No asking him
   how it tasted.
7. After an espresso shot made with a recipe that has milk, open the home Steam section by itself with
   the recipe's jug selected and the milk weighing ready. Never for non-milk recipes, a flush or an
   aborted shot. The coffee cup is still on the scale when the shot ends: ignore it until lifted, so
   it is not taken for the jug. Never start steam by itself.
8. Shot Review runs off the right edge on his Android tablet (2000x1200) for the most recent shot only,
   however it is opened (his screenshots, 28 Dec). Cause seen: the milk "Jug" button, which shows only
   on the last saved shot, pushes the header row past the screen and the whole page widens with it.
   Decided: remove the Jug (milk weigh) button from Shot Review altogether; milk belongs to the home
   Steam section (item 7), which must be open and ready when he comes back from Shot Review. Keep
   the header on one line: he hates wrapped rows ("cheap and unintentional"), so wrapping is a very
   last resort anywhere. When short of room: tighter gaps, then several warning badges become one
   ("2 issues", opens Shot Summary), and only if
   it still does not fit, shorter labels ("Reference", "Recipe"). He prefers the full names. Stop any row
   widening the page, and picture it at 2000x1200 with every badge and
   button showing.
9. Home: move the status dot, power and settings back to the bottom left (he finds the top irritating).
   One line under the notes column: dot, power, settings on the left, the floppy disk at its right end.
   Take them out of the top bar.
10. Shot History and Favourites rows: chef's hat when the shot came from a recipe, compass when not, the
   same two icons as beside "Next Shot" on home. They replace the drink-type icon (steam for a latte).
11. Warm-up experiment: judging of the first shot of the day is on hold until he reports back.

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
