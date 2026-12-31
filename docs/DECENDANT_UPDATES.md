# Decendant handover

Read this first, before any monthly update check or any work on this repository. It records how
Decendant differs from official Decenza, what Mark decided, and how updates are brought in.

## Where we are

- Official Decenza is merged up to: **v2.2.3** (`7e0933284`). Use that commit as the merge base for
  the next update. This repository does not share git history with the official one, so
  `git merge-base` finds nothing; pass the base explicitly:
  `git merge-tree --write-tree --merge-base=<last official commit> main <new official tag>`.
- Before that, Decendant was built on `99d06f9d6` (between 2.2.1 and 2.2.2).

- The GitHub project was renamed from `Decenza-Lab` to `Decendant` on 31 Dec 2026. GitHub forwards the
  old name; never create a new project called Decenza-Lab, or old links and app updates break. Copies of
  the app up to build 3719 still look for updates at the old name.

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
| Next Grind | `GeniusGrindDialog.qml`, `grindSuggestionFor` | This bean on this profile first; a shot on another profile counts only when there is none, and is called a rough estimate. Suggested grind, what-if for another bean or profile, plus and minus |
| Equipment category | `SettingsCalibrationTab.qml` | Tab id is still `calibration`. Machine on the left, his kit on the right; grind anchors are chosen here, not on Shot Review |
| Diagnosis | `src/ai/shotanalysis.*` | One verdict shared by Shot Summary, Next Grind and the AI; judges on targets and curves, never asks about taste |
| Graphs | `ShotGraphView.qml`, `HistoryShotGraph.qml` | Thinner lines, no axis titles, tighter margins, 10 bar axis on review |
| Data box | `GraphReadout.qml` | One see-through box fixed at the top left of the plot, plus the time at the crosshair; the same on Shot Review and Compare. He does not want it moving from side to side |
| Notes box | `ExpandableTextArea.qml` | Opens to read, tap to type; stays above the Android keyboard |
| Grind on Compare | `GraphReadout.qml` | First row of the box; amber when the shots differ |
| Step popups | `StepEndTip.qml`, `ProfileStepText.js` | Hover, tap or press and hold a step's name on Shot Review: why it ended |
| Final time | `GraphEndTime.qml` | Bold end time with its own tick on Shot Review, home and Compare; ordinary numbers make way |
| Steam after milk shots | `LabHome.qml` (`openSteamNext`) | A shot from a milk recipe opens the Steam presets, now or when he is back from Shot Review, but only at Ready (`canWeighMilk`): the milk offer is refused while the shot is Ending. Never starts steam. The Linux run weighs a simulated jug after a shot (`29-jug-weighed.png`) |
| Shot Review header | `PostShotReviewPage.qml`, `QualityBadges.qml` | Always one line: badges combine ("2 issues"), then labels shorten, then the "Based on" note is cut. No jug button, no barista |
| Home controls | `LabAppControls.qml` | Dot, power, settings at the bottom left, floppy disk at the end of that line; not in the top bar |
| Copy button | `localclipboard.cpp` | Plain Windows clipboard, "Copied" only when it worked. The Windows build presses it and checks ("COPY OK") |
| Row icons | `ShotHistoryPage.qml`, `AutoFavoritesPage.qml` | Chef's hat for a recipe shot, compass for the rest |
| Phone page | `phone_page.h`, `phonescreen.cpp`, `handlePhone` in `shotserver.cpp` | Replaces the Pocket app: `/phone` shows on/off, temperature, water and a connection light, plus the tablet's own screen to tap. QR code under Settings > Connections > Network. It uses the tablet's own certificate, so a browser warns and Chrome will not install it. From 3717 the same page is on the Remote Web Access (Tailscale) link, `/web/<token>?to=phone`, where phones install it as an app; the QR code shows that link when it is active, and the home address stays as the backup. Plain http was not chosen because that weakens the original security. The Linux run drives it in Chrome (`tools/lab/phone_page_check.py`, `phone_install_check.py`, pictures `4*-phone-*`) |
| Phone widget | `widget/` (its own small Android app), `decendant-widget.yml` | The mug on the phone's Home screen: green line on, red X off, faded grey when unknown; one tap switches the machine. Set up by scanning the Phone Page code. Uses `/api/power/*` over the Tailscale link. Android allows a check only every 15 minutes, plus after a tap and while heating. The workflow tests it on an emulator (pictures on branch `widgetshots`); with `-f publish=true` it signs it and puts it on branch `downloads`. Never put it on the release page: the app's updater installs the first .apk there, so exactly one may be on it (`Decendant_<version>.apk` from 3719; the build deletes the old `Decenza_` name). Raise `versionCode` in `widget/build.gradle` for each new one |
| Presets row | `LabHome.qml` | Centred under the button it belongs to |
| AI flavour advice | `shotsummarizer.cpp`, `profile_knowledge.json` (`summary`) | Two routes, subtle and really different; the AI sees what each profile tastes like |
| Name and identity | installer, Android manifest, icons | "Decendant", publisher SnapTo, own install identity, own logo. Official strings are renamed in one place, `TranslationCatalog::resolve`; folders keep the old name on purpose |

Removed on purpose, do not bring back: Shot Map, the Pocket app's relay through Decenza's server, crash reports to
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
2. After an in-app update the tablet stays on its home screen instead of reopening Decendant (30 and
   31 Dec 2026). The code is intact; it needs Android's "Display over other apps" for Decendant, and he has
   not yet said whether that is on. The app asks for it once only and shows its state nowhere: a permanent
   line in Settings > About was offered. If the permission is on and it still fails, look at
   `UpdateRelaunchReceiver.java`.
   31 Dec 2026: Mark found "Appear on top" was OFF for Decendant and has switched it on. The next update is the test.
3. Recipe page (31 Dec 2026, his video): changing a recipe to a drink with hot water greys out Save until a
   cup is chosen in the Hot water card. DECIDED by Mark: the cup must not be required; Save works without one.
   The rule is `WaterAmount::definitionError(requireVessel)`, used by the page, storage, `recipeservicesource`
   and the MCP recipe tool. Removing it there is not enough: `WaterAmount::plan()` also requires a vessel, and
   `RecipeWaterState::startError()` would then refuse to start hot water while that recipe is active. A recipe
   with water but no cup must leave the live hot water setting alone and never block it. A chosen cup keeps
   working as now (choosing the recipe selects that water preset). Official Decenza 2.2.3 has the same rule.
4. "Support This Project" in Settings > About still shows the Decenza developers' donation codes; asked
   whether to remove it.
5. Phone page, Remote control (31 Dec 2026): the app fills only a third to a half of the picture, with blank space
   below and beside it, also with the phone sideways. CAUSE (reproduced with Qt 6.12): on a screen with device pixel
   ratio above 1 `grabToImage()` returns an image that carries that ratio and is that many times larger than asked.
   `PhoneScreen::grab()` paints it onto a plain image, so it is drawn at 1/ratio size in the top left corner.
   Taps are placed by the full picture, so they land in the wrong spot too. Fix: `image.setDevicePixelRatio(1)`
   before painting and divide the asked size by the ratio. Test with QT_SCALE_FACTOR=2 (CI ran at 1, so it passed).
   Separate offer: turn the picture sideways when the phone is held upright.
6. Release notes: Decendant is its own app now, so no "experimental redesign of Decenza" line in them.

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
7. Store package: the Windows build leaves a "Decendant-Microsoft-Store-package" artifact. Its version is
   `2.2.<build>.0`, so every build is newer than the last. Send it to him zipped.
8. Update this file: the merge base, the decisions, the waiting list.
