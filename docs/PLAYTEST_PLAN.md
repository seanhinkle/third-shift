# Assembly prototype playtest plan

This plan covers the first two-minute assembly station. The home, diner, promotions, upgrades and endings are later milestones.

## Automated model checks

The focused runner is `tests/test_shift_model.gd`. Run it from the project root:

```sh
godot --headless --path . --script res://tests/test_shift_model.gd
```

The runner checks scoring (including the first qualifying count and exact 85% threshold), part accounting, input gating, focus, break dialogue and timing, pause and restart without rendering a scene. Its exit code and printed summary are evidence for those model rules. It does not establish that the scene looks right or feels enjoyable.

## Human playtest

Use the engine version and launch method in README. Record the exact build/commit, display size and input device before playing. For each case, record **Pass**, **Fail** or **Not run**, followed by the observation. The table contains expected results, not claimed test outcomes.

| Case | Setup and player action | Observable expected result | Actual result |
| --- | --- | --- | --- |
| First shift | Launch a fresh build and read the start screen | Controls, four bolt positions, quota and the purpose of timing are understandable before the clock begins | Not run |
| One part | Tighten four distinct bolts, then try the final bolt again | Exactly one part is added; the next component arrives once; a repeated release cannot duplicate output | Not run |
| Quick tapping | Tap a bolt with very short clicks/releases | The minimum hold rule prevents zero-time parts; feedback explains the rejected action | Not run |
| Volume comparison | Play one deliberately slow accurate shift, then one faster acceptable-quality shift | Results expose output and accuracy separately; the productive shift can earn more despite lower accuracy | Not run |
| Quality reward | Reach the quota and the displayed quality threshold; compare with missing either threshold | The extra quality payment appears only when both targets are met; the result explains eligibility | Not run |
| Focus affordance | Compare the torque window at the beginning, after working, and after the break | The acceptable window changes visibly with focus; player control still determines timing | Not run |
| Smoke break | Start the available break while enough shift time remains | Work stops, the same clock continues, the supplied dialogue is visible, focus improves and health cost is shown | Not run |
| Repeated break input | Press/click the break control repeatedly during and after the break | No repeated boost, repeated health cost, second break, or assembly input is accepted | Not run |
| Break at the bell | Request a break near the end of the shift | The clock ends the shift once; the player is not stranded in a break scene | Not run |
| No completed parts | Allow a shift to finish without shipping anything | Accuracy is a finite zero, production pay is zero, and no quality bonus is awarded | Not run |
| Partial last part | Tighten fewer than four bolts before time expires | The unfinished part does not become shipped output; its bolts do not change shipped-only accuracy; the result remains understandable | Not run |
| Exact boundary | Finish a bolt near the final tick, then continue holding/clicking after the bell | Results stay fixed; post-shift actions cannot change output or pay | Not run |
| Pause and resume | Pause during work, and during a break if supported; wait, then resume | Shift and hold/break clocks remain frozen while paused; resuming restores a sensible input state | Not run |
| Keyboard route | Use the documented bolt-selection keys, hold/release key and break key | The full shift is playable without a mouse; repeating selection cannot bypass input rules | Not run |
| Mouse route | Use hover, click, hold and release; move off a target while holding | Selection and active wrench feedback match the action; no target is completed accidentally twice | Not run |
| Restart | Finish a shift, then restart | Time, focus, health, bolts, output and break availability reset to the documented initial state | Not run |
| Readability | Try the smallest supported window and one larger window | Bolt targets, torque window, time, output, quality and result amounts remain legible; decorative art does not obscure input | Not run |

## Questions only a player can answer

After three shifts, ask:

- Did you want to restart to improve your output?
- Did you understand why each bolt received its quality result?
- Did rushing and aiming carefully feel like different choices?
- Was taking the break a tradeoff you considered, or an automatic action?
- Did the repeated task feel satisfying, fatiguing, frustrating or monotonous?
- Did the workplace feel like the approved Flint setting?

Record specific moments and the associated output/quality, rather than only a general rating. Change one timing or reward parameter at a time when comparing revisions.

## Validation record

QA's isolated copy of the M1 model and balance file ran the command above with Godot 4.8.stable.official.6b1d9928d: **155 checks, 0 failures; exit 0**. This was an automated model-only check, not a rendered scene test. The coordinator reran it against the integrated project: **155 checks, 0 failures**. A separate scene event-routing test (`godot --headless --path . --script res://tests/test_station_input.gd`) passed **16 checks, 0 failures**, including keyboard/mouse event injection, break, pause and restart. Godot editor import and 10-frame headless scene startup also succeeded. These are not visual or human-playtest results.

The human cases above remain **Not run** until an actual player performs and records them.
