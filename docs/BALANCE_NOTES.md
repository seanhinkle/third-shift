# Assembly prototype balance notes

## Design priority

Sean's requirement is that pure production volume matters most. Accuracy is measured separately, and strong output plus strong accuracy earns an additional reward.

The initial model uses a simple pay shape:

```text
total = base pay + completed parts × part rate + conditional quality bonus
quality bonus applies only when completed parts ≥ quota AND accuracy ≥ quality threshold
```

The first prototype's numbers are tunable test values, not a settled economy or a claim about historical factory wages. The timing window, quota, break cost and long-term recovery rules remain design decisions to evaluate through play.

## Initial tuning (prototype proposal)

These values match the initial `data/balance.json`, not a settled economy or historical wage data. Pay amounts are abstract game units.

| Setting | Initial value |
| --- | ---: |
| Shift length | 120 s |
| Bolts per part | 4 |
| Production quota | 24 parts |
| Base pay / rate / quality bonus | 20 / 1 per part / 10 |
| Quality threshold | 85% accurate shipped bolts |
| Torque target / minimum hold | 0.62 s / 0.43 s |
| Focus / health at shift start | 75 / 100 |
| Focus decay while working | 0.55 points/s |
| Torque window half-width | 0.055 s at zero focus, 0.155 s at full focus |
| Smoke break | One per shift, 8 s, +35 focus, −4 health |

The smoke break changes stats immediately, stops assembly, and consumes the same clock. Focus does not decay during the break itself. The model cancels any current wrench hold; the station only offers the break when the wrench is idle. Finished bolts on a partial component are retained when play resumes, but count for neither output nor accuracy unless that part ships.

## Worked scoring examples

These are hypothetical completed shifts with the initial tuning, not measured player outcomes. Accuracy is calculated from accurately tightened bolts divided by shipped bolts; partial components do not count. The threshold is inclusive and checked against the exact, unrounded percentage.

| Shift | Completed parts | Accuracy | Base | Production | Quality bonus | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| No output | 0 | 0% | 20 | 0 | 0 | 20 |
| Slow and nearly perfect | 18 | 71/72 = 98.6% | 20 | 18 | 0 | 38 |
| Productive, acceptable quality | 35 | 98/140 = 70% | 20 | 35 | 0 | 55 |
| Quota, just below threshold | 24 | 81/96 = 84.4% | 20 | 24 | 0 | 44 |
| Quota, first qualifying count | 24 | 82/96 = 85.4% | 20 | 24 | 10 | 54 |
| Exact quality threshold | 25 | 85/100 = 85% | 20 | 25 | 10 | 55 |
| High output and quality | 35 | 126/140 = 90% | 20 | 35 | 10 | 65 |
| Same quality, more output | 40 | 144/160 = 90% | 20 | 40 | 10 | 70 |

This keeps a productive shift ahead of a low-output near-perfect shift. The quality bonus is worth a bounded amount of output: it can make careful play competitive over a small output difference, while large volume differences still dominate.

## What to watch for in the first playtest

With zero input overhead, a 0.43 s minimum hold allows up to 69 parts in 120 seconds; centered 0.62 s holds allow up to 48. Real performance will be lower. The faster inaccurate style may dominate the extra 10-unit quality bonus, so test whether players can find a satisfying faster *accurate* rhythm near the timing-window edge. Do not treat the theoretical maxima as player targets.

An eight-second break costs roughly three centered parts of theoretical work time. Its leverage is that a no-break shift falls from 75 to about 9 focus, narrowing the window from ±0.130 s to ±0.064 s. Taking a break after focus falls enough to accept the full 35 points restores up to 0.035 s on each side and costs four health points. This is a timing tradeoff to test, not yet a claim that the break is balanced.

## Timing and break questions

- **Quota reachability:** a new player should make visible progress before the bell. Record how many parts a first-time player completes before changing the target.
- **Minimum hold:** this should block instant tapping without making every bolt feel unresponsive. Confirm that rejection feedback is obvious.
- **Accuracy window:** compare the visible tolerance at high and low focus. Focus should change the affordance rather than silently assign quality.
- **Break cost:** the break consumes the same shift clock. Its focus benefit should earn back enough confidence or quality to be tempting, without being the only sensible route.
- **Health cost:** the first station shows an immediate mechanical cost. Health's value over a whole week cannot be balanced until the daily loop exists.
- **Partial parts:** a partly assembled component is not shipped output. The model excludes all its bolts from shipped accuracy. Confirm that the player understands why displayed accuracy changes only when the component ships.
- **High output, very low quality:** if minimum-duration bolts become the only attractive strategy, compare a smaller quality reward adjustment or a timing-rule change through play. Preserve volume as the primary requirement.
- **Over-holding:** quality feedback and the permitted hold range should be consistent so players can learn the wrench rhythm.

## Open decisions to carry forward

Severe-defect consequences, waste or rework, repeat smoke breaks, preparation effects, upgrades, promotion thresholds, and persistent health/money are outside the first station's scope. Treat them as proposals when discussed.

Use the [playtest plan](PLAYTEST_PLAN.md) to record actual results. The worked examples are mathematical illustrations; enjoyment and input clarity require a player.
