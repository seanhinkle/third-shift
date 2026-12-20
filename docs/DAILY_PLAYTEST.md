# M2 daily-loop playtest

This is a test plan, not a record of gameplay success. The M2 campaign prototype connects the M1 station to the worker's evening preparations, optional diner visit, morning stop and daytime sleep. All prices, effects, and dialogue are provisional, not historically researched or final story canon.

## Automated checks

From the repository root, using Godot 4.8 stable:

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tests/test_daily_model.gd
godot --headless --path . --script res://tests/test_shift_model.gd
godot --headless --path . --script res://tests/test_station_input.gd
godot --headless --path . --script res://tests/test_daily_loop.gd
```

The daily test runner checks all choice branches, cost and affordability, clamping, repeated/invalid actions, actual M1 shift stats and results, unique settlement and a two-day progression. It also checks JSON checkpoint restoration at every safe phase and rejection of malformed saves without state mutation. The existing M1 runners cover factory mechanics and synthetic event routing. The daily-loop scene runner exercises the actual campaign scene, keyboard/mouse event injection, shift acknowledgment, one-time pay, new-game confirmation and corrupt/valid checkpoint recovery using an isolated temporary save. None measures artistic quality or gameplay feel.

## Human playtest (pending)

Record the build/commit, operating system, window size and input device. Start from a fresh campaign; note every day, choice, wallet balance, health, focus, and shift result. For each case record Pass/Fail/Not run and an observation.

| Case | Player action | Expected observation | Actual |
| --- | --- | --- | --- |
| First evening | Start a new game; inspect the home options; choose coffee and a cigarette | Day/clock/persistent stats and price/effects are understandable; the boost costs health. The home feels modest and occupied, not abandoned. | Not run |
| Route to work | Choose the diner on one day and direct route on another | Both options work; the direct route does not force the diner visit or a charge. | Not run |
| Diner exchange | Try breakfast, just coffee, and leaving during separate visits | The waitress's reaction matches the selected action. Prices, stat effects and the resulting route are clear; dialogue has the grounded, slightly odd tone. | Not run |
| No cash | On a fresh test state with insufficient money for paid choices (if available), inspect and attempt them | Disabled/unaffordable choices cannot deduct cash or advance; a free route remains. Do not edit the main save unless it is backed up. | Not run |
| Shift transfer | Compare high- and low-focus preparations on separate days | Focus/health carry into work; the torque tolerance differs; ordinary M1 work, pauses and break still operate. | Not run |
| End of shift | Complete some parts; optionally take the break; acknowledge the summary | Credits equal the factory result once. Morning stats include work and break effects; repeated acknowledgement cannot re-credit earnings. | Not run |
| Morning choices | Take the free route home, bar, or liquor-store option on separate mornings | Entry is free; each venue offers chat, a purchase or a free exit. Costs/effects apply only at purchase and are reflected before sleep. | Not run |
| Daytime sleep | Continue past rest and start the next day | Day increments once; wallet persists; restores only the displayed amount of focus/health up to their ceilings. The next shift uses those actual values. | Not run |
| Two-plus days | Play at least two shifts with different preparations and morning destinations | Daily choices feel consequential and the loop doesn't get stuck; running wallet totals agree with purchases and paid shifts. | Not run |
| Resume checkpoint | Exit at a non-work phase; reopen. Separately close during a shift then reopen; finally reopen after earnings were acknowledged | Restores safe phase/values, replays a partially completed shift from its pre-shift checkpoint, and does not award previously credited money twice. | Not run |
| New game | Try the reset action, cancel, then confirm | Cancel preserves progress; confirmation starts at day one with initial stats and clears the previous summary. | Not run |
| Readability and controls | Try mouse and keyboard routes, resizing where supported | All choices remain visible and interactive, disabled actions are distinguishable, selected routes are apparent, and text does not clip. | Not run |
| Art/tone review | Observe the evening home, commute, diner, station, and morning/rest scenes | Time progression and the modest working-class setting read clearly, with restrained warm/cool contrast and no misplaced modern props. | Not run |

## Questions for Sean

- Is the routine recognizably Flint, or should the home, commute and diner change before further story work?
- Does a choice trade money or health for enough focus to matter? Is any one route always best?
- Does the first conversation feel authentic? What should the waitress remember or reveal on later days?
- Does the morning decision feel like self-care, temptation, or simply a compulsory click?
- Does sleeping restore too much, too little, or enough to make consequences over several days interesting?
- Does the assembly loop complement the day structure? The separate [M1 playtest plan](PLAYTEST_PLAN.md) still needs a hands-on playtest.

## Validation record

In QA's isolated working copy using Godot 4.8.stable.official.6b1d9928d, editor import succeeded. The final M2 daily model and data passed `test_daily_model.gd` (**459 checks, 0 failures; exit 0**). The unchanged M1 model and standalone station scene also passed their existing tests (**155 and 16 checks respectively, 0 failures; exit 0**). The coordinator reran all tests in the integrated project: 459 daily model, 155 shift model, 16 standalone station-input, and 43 daily campaign scene/checkpoint checks, **673 total, zero failures**; Godot editor import and 10-frame headless campaign startup succeeded. Neither isolated nor integrated runs measured graphical quality or human gameplay.

Human cases remain **Not run** until a desktop tester actually performs them.

## Morning visits and older saves

After a settled shift, test both White Horse and Super-K: free entry, one optional chat, reload with that chat disabled, unaffordable purchase, free exit and a purchase at the existing price. Check the original actor, counter/register masking and reset overlay. A double-click on a venue action must not immediately select the next screen’s sleep button. Compare diner/venue dialogue on days 1, 2 and 3; day 4 should hold the last authored lines. Load an original v1 checkpoint in each old phase and preserve its wallet/condition; a paid old visit in REST must remain completed. See [MORNING_VISITS.md](MORNING_VISITS.md) and the focused native/browser tests.
