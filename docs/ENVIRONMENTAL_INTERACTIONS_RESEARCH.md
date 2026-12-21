# Observation, routine and small scene interactions

Research brief, 21 December 2026. Sean named **Disco Elysium** and **The Excavation of Hob's Barrow** as thematic influences and suggested clickable things that sometimes animate and sometimes affect a location. A dedicated research agent examined developer material; the coordinator checked the sources and adapted the findings to Third Shift. This document records the initial research and proposals. The later [interest-director selection and coordinator implementation](INTERACTION_DIRECTION.md) now deliver eight details; other suggestions here remain proposals.

The useful direction is a small, familiar world with objects worth noticing: private thoughts, worn habits, a response from somebody nearby, and changes between repeated visits. The assembly job and daily routine stay central.

Sean subsequently asked for interactions in the home as well. Include the house in the first proposed interaction pass, with further domestic objects available for later content. The specific props and responses below remain drafts.

## Findings and adaptations

| Source finding | Proposed use in Third Shift |
| --- | --- |
| ZA/UM's 2016 design post describes thoughts interjecting before the player decides whether to say something. The official FAQ also describes thoughts discovered through observing the environment. The earlier post is development intent, not a complete specification of the released game. [D1, D2] | A noticed object can produce a short, contradictory private reaction and optionally unlock something to ask. Start with authored lines responding to fatigue, habit or pride; a new skill tree is unnecessary. |
| Writer Justin Keenan describes a small but deep geography with reasons to return to characters. He also describes deliberately bounded political agency. [D3] | Revisit the same house, diner and morning stops. Let a notice, missing regular or conversation change. A worker can affect money and relationships while closures and disappearing opportunities exceed his control. |
| Robert Kurvitz discusses writing mistakes as meaningful characterization and later reactions. [D4] | An awkward comment can become a remembered embarrassment or callback. This is a proposed writing principle; it does not mean every failure in Disco is harmless or advances progress. |
| Hob's Barrow designer Shaun Aitcheson describes a compact setting that creates confinement, a strong sense of place and occasional warmth. The publisher describes the cast's distinct stories and motives. [H1, H3] | Let familiarity become oppressive across repeated days. The worker knows this town; other people's omissions can leave the player uncertain. The waitress can remain warmly talkative while the surrounding situation deteriorates. |
| Aitcheson credits writing, sound, music and John Inch's uncanny close-ups for the slow atmosphere. [H2] | Use selective short inserts or sound changes: a compressor starting, a hand hovering over a bottle, a vibrating light. Keep most scenes ordinary enough for these moments to register. |
| Wadjet Eye describes pixel animation and a modern point-and-click interface. A developer-badged support reply specifically confirms hotspot reveal with Space. [H3, H4] | Provide readable clickable objects, labels and an accessible reveal control. Choose our own controls: Space already operates the wrench. The actual Hob's Barrow mechanic is supported by developer guidance, not inferred from marketing. |

These are influences on observation, voice and atmosphere. Specific Flint incidents, closure notices, staff histories and dialogue remain original fictional proposals. The examples establish no new historical claim about the real venues. Supernatural causes remain open in the main design brief.

## A small vocabulary of responses

1. **A moment:** immediate acknowledgement, a short animation/sound, then normal play. Repeating it gives no reward. Example: the refrigerator compressor shudders into life.
2. **A changed room:** a visible or audible state lasts for this visit. Example: the radio stays on the station selected by the player.
3. **Something remembered:** an observation enables one later response or conversation. Example: reading a notice makes a question available during a scheduled coworker visit.

These can be independent. Looking does not need to spend money or change a stat to be worthwhile. Buying, consuming or accepting a drink is a separate, explicit choice with its existing/proposed effects shown before confirmation.

## Original interaction menu — proposals

| Location and object | What the click does | Scene or story effect | Relative scope |
| --- | --- | --- | --- |
| House: refrigerator | Compressor clicks; a magnet rattles for a few frames | A private remark about putting off a small repair; cosmetic only. Keep the house worn and serviceable. | Small prop animation |
| House: pay envelope and bills | Brief close-up and one thought about what the shift was worth | May open a later money conversation. Inspection does not pay bills or alter the wallet. | Text/insert |
| Diner: radio | Turn a dial; static resolves; the selected station remains audible/visible | A short, fictional local bulletin changes on an authored day and may prompt a waitress response. Text captions work before original audio is ready. | Small prop + visit state |
| Diner: sugar dispenser | Tap or shake; the waitress reacts briefly | Familiar, weary small talk. Once-per-visit authored reaction; no focus/health farming. | Prop + existing portrait |
| Diner: newspaper | Open an original local headline | Enables one question about a closure or disappearing jobs. Headline/answer can change between authored days. | Text + remembered observation |
| Factory: noticeboard before clock-in | Inspect an overtime sheet layered over an older notice | Enables a question at the next suitable coworker encounter from #32. Specific employer/news details are fiction. | Text + remembered observation |
| Factory: lunch cooler during a coworker visit | Lid opens; bottles rattle | A beer offer can be accepted or declined through the encounter's explicit choice. Looking alone gives no drink or stat effect. | Depends on #32 encounter/art |
| Smoke area: ashtray | Tap ash; a few embers settle; player gives a short remark | Cosmetic. It does not award a second break boost or apply a second health cost. | Small prop; reuse smoke timing |
| White Horse: an empty black spindle chair with its red seat | Brief chair scrape or bartender glance; optional question about the usual customer | A later visit changes the response or place setting. The missing regular's circumstances remain to be written. | Approved chair look + text/visit variant |
| White Horse: jukebox selector | Selector lights, mechanism clunks, music/ambience changes | Possible bartender reaction. Any fee is explicit. Jukebox placement is fictional staging requiring art review, not a verified historical fixture. | Extra prop + original audio; later |
| Super-K: cooler door | Door opens; compressor pitch and condensation change | Brief clerk reaction; closing it restores the prior state. Looking never buys or consumes a bottle. Interior staging remains provisional. | Prop/audio + local state |

All sounds, bulletins, headlines and dialogue would be authored for Third Shift. No source-game dialogue, puzzles, characters, soundtrack or layouts are being copied. Physical props need production art; concept boards are references rather than ready-made animation layers.

## Home interactions — requested expansion

The home should feel lived in: a modest detached house with working appliances, cheap finishes and ordinary clutter. Follow the [approved house/kitchen studies](ART_DIRECTION.md) and [home board](../art/boards/01-workers-home.png). These objects can be staged within the existing evening kitchen and morning rest screens; a new explorable house map is not needed for this pass. TV/phone placement and any later living-room view remain layout proposals.

| Object | Click response | Possible change between visits | State and scope |
| --- | --- | --- | --- |
| Refrigerator | Open the door; the light comes on, a magnet rattles and the compressor hums. Close it again. | A short remark changes with fatigue or the authored day. It continues to function. | Brief prop animation; door state local to the visit. Looking gives no food or stat effect. |
| Pay envelope and bills | Inspect a few papers and a private thought about where the money will go. | An authored later visit adds a letter or a different reaction. Paperwork changes on story days, not automatically every shift. | One remembered observation can support later conversation; inspecting never pays a bill or spends cash. |
| CRT television | Switch it on, change a channel or turn it off; a small screen glow changes the room. | An original local bulletin, advertisement or rerun caption can vary over authored days. | Local room/ambience state. Captions first; original audio later. Reduced motion uses a steady image. |
| Answering machine | The message light blinks; press Play for a short original message with text. | Later messages can hint at a missed connection or a change at work. Sender, relationship and plot remain open. | Acknowledging a message can be remembered. Listening again gives no repeated reward or automatic commitment. |
| Bedroom curtains | Open or close them; morning daylight changes the room. | After work, the same room feels different from the evening preparation screen. | Local visual state. Initial proposal leaves the existing sleep result intact; no hidden health/focus penalty. |
| Work boots by the door | Nudge a boot, inspect worn soles, or get a dry private remark. | The text can reflect fatigue or something that happened at work. | Small prop reaction; no new equipment/inventory system in this pass. |

Draft original lines could include “Overtime money. Already somebody else's.” at the papers and “Should've dried these out.” at the boots. These are sample writing, not established character history or final dialogue.

The house can change gently across repeated days: a new message, a rearranged paper stack, a different television bulletin, a familiar object provoking a harsher reaction. Preserve its functioning structure and ordinary domestic appearance. Any future relationship, debt event or habit consequence needs its own authored decision; this prop list does not establish a spouse, children, lender or fixed personal crisis.

Keep preparation and rest choices clear. Coffee, cigarettes, food and sleep retain their explicit model-owned effects. An ashtray, appliance or mug animation must not silently repeat those effects. The first implementation should reuse the existing screens, readable interaction labels and shared pause/reduced-motion behavior.

## Initial prototype recommendation (superseded by the director selection)

Start the interaction layer with **the home refrigerator and pay-envelope/bills**, alongside **the diner radio, pre-shift noticeboard and White Horse chair**. The home pair gives the opening screen a small physical response and a personal observation; the other objects cover room state, a coworker question and a familiar place changing between visits. Use captions, simple prop states and existing portrait reactions first. A jukebox with a new music system can follow later if the smaller pass works.

The noticeboard should connect to #32's coworker encounter rather than creating a separate conversation engine. Conveyor clarity and coworker activity in [#32](https://github.com/seanhinkle/third-shift/issues/32) remain the next gameplay priority. This research supplies optional content for that work and the later daily scenes; it adds no new mandatory puzzle or milestone exit condition.

## Interaction and animation contract — proposed

- **Find it easily.** Generous regions, a short hover/focus label and a visible “Look around” control that reveals available objects. Support keyboard focus/activation and an equivalent list if a scene's pixel art is difficult to read. Do not bind the reveal action to Space, the current assembly action. Check the complete binding table before selecting a shortcut.
- **Acknowledge, then release control.** Respond immediately; keep cosmetic actions brief and allow dialogue/insert dismissal. Prevent the click that closes an insert from triggering a purchase, bolt or exit underneath it. Preserve focus and pointer scaling through resizing and letterboxing.
- **Keep work readable.** Start factory inspection before clock-in or within an established break/encounter state. No object insert may intercept a held bolt action. For any later inspection during work, explicitly show whether the clock continues or is paused; decide that rule with #32 and prevent replay from becoming a time exploit. No hidden inspection charge is proposed for untimed daily screens.
- **Reuse the animation contract.** Stable character identity, palette, pixel grid and shared portrait states from [CHARACTER_ANIMATION.md](CHARACTER_ANIMATION.md). A prop action owns its own small clip and returns to a defined state. Pause, feedback capture, focus loss and reduced motion also apply to new effects. A static state/text equivalent carries the same information under reduced motion.
- **Let the models own consequences.** A visual clip never awards focus, spends money, ships a part, settles pay or advances the day. Cosmetic actions are transient; visit changes and durable observation flags have different lifetimes. Meaningful observations need stable IDs and an intentional save migration if campaign fields change. Do not insert arbitrary hotspot IDs into the existing validated v2 venue `used_choices` list. Preserve free exits, exactly-once purchases and older saves; see [MORNING_VISITS.md](MORNING_VISITS.md).
- **Bound the writing.** A few objects per location and a small set of authored day variants. Preserve the final variant on later days, as current venue dialogue does. Repeated clicks can fall back to a short response. Inventory combination chains and a full internal-skill RPG would substantially expand this prototype's scope.

Future acceptance should check discovery without pixel hunting, readable responses, distinct animation/local-state/remembered outcomes, safe repeat/reload, visible prices, free exit, input ownership, pause/reduced motion and unchanged production/pay rules. These are proposed checks; no new gameplay tests or human acceptance are claimed by this document.

## Source register

Accessed 21 December 2026. The research used the linked developer statements and support documentation, not hands-on play or frame-by-frame trailer analysis. The source pages were opened by the research agent and coordinator. Dates below are page dates, not present-day venue evidence.

| ID | Primary material | Date / limits |
| --- | --- | --- |
| D1 | [ZA/UM: On skill checks](https://discoelysium.com/devblog/2016/09/19/on-skill-checks) | 19 Sep 2016. Early development design; distinguish intended rules from shipped behavior. |
| D2 | [Official pinned Disco Elysium FAQ](https://steamcommunity.com/app/632470/discussions/0/3175526477766541689/) | Originally 14 Oct 2019; later Final Cut edits. Used for environment/thought discovery. |
| D3 | [GDC Podcast ep. 25: Justin Keenan on player agency, politics and narrative design](https://gdconf.com/article/player-agency-politics-and-narrative-design-in-disco-elysium-gdc-podcast-ep-25/) | Article date not displayed. Used published interview highlights, not an independently transcribed full episode. Current event-navigation dates are unrelated. |
| D4 | [ZA/UM: Choose Your Own Misadventure — Part 2](https://discoelysium.com/devblog/2019/07/23/choose-your-own-misadventure-part-2) | 23 Jul 2019. Canard PC's Kurvitz interview republished by ZA/UM. Source contains scene spoilers; this brief omits them. |
| H1 | [The Escapist: Aitcheson interview on folk horror](https://www.escapistmagazine.com/folk-horror-interview-shaun-aitcheson-angel-poulain-excavation-hobs-barrow-tales-from-candleforth/) | Last updated 22 Jun 2023. Only Aitcheson's answers about Hob's Barrow used; the page also interviews a different game's developer. |
| H2 | [Dread Central: interview with Shaun Aitcheson](https://www.dreadcentral.com/interviews/491057/hobs-barrow-shaun-aitcheson/) | 7 Nov 2022. Used the designer's account of atmosphere and close-up animation. |
| H3 | [Wadjet Eye: The Excavation of Hob's Barrow](https://wadjeteyegames.com/games/the-excavation-of-hobs-barrow/) | Undated official publisher description. Supports broad interface, cast and pixel-animation features. |
| H4 | [Developer-badged Steam support reply](https://steamcommunity.com/app/1182310/discussions/0/3367027665177557379/) | 29 Sep 2022. Confirms Space hotspot reveal. The linked discussion contains minor puzzle spoilers; no solution is reproduced here. |

The initial [Graphify snapshot](GRAPHIFY.md) predates this brief and the new DESIGN/README references. It has not been semantically refreshed by this documentation task; use these direct links for the new direction.
