# Last Evidence — Architecture & Rules

A murder-mystery deduction game in one HTML file (`LastEvidence.html`). It's the web version of the [Last Evidence](https://github.com/ChinmayaGit/LastEvidence) Android app and uses the same suspects, rooms and weapons.
**Play:** [LastEvidence.html](../LastEvidence.html) · PeerJS online + solo vs bots · shared kit in [`shared/`](../shared/README.md)

---

## Overview

> One suspect, one weapon and one room go into a secret envelope. Players move through a 3×3 mansion, make suggestions in rooms, and other players secretly disprove them. The first correct accusation wins. Multiplayer is **host-authoritative WebRTC**: guests send intents, and the host deals the cards, rolls the dice, runs the refute chain and sends each player a private `playerView`, so no client ever holds another player's hand or the envelope.

---

## Making it easy to learn (the Android version's pain points)

| Problem | Web answer |
| --- | --- |
| Unclear what to do next | A **turn banner** with a 3-step bar (Move → Suggest → End/Accuse) and only the buttons that are valid right now |
| Counting squares | After **Roll**, reachable rooms glow with "Tap to enter" and reachable hallway squares pulse; one tap moves you |
| Refuting is confusing | The refuter gets a modal with **only their matching cards**. With one match, it says "you must show it" |
| Notebook bookkeeping | **Smart notebook**: your own cards, cards shown to you and logical deductions are crossed out automatically, and the envelope card is starred |
| When to accuse? | When one card per category is left, the banner and the Accuse button get a ⭐ and the picker pre-selects them |
| First run | A two-step coach bubble points at Roll and then the board (shown once). The full "How to play" stays one tap away, and a 3-icon summary sits on the home screen |

The smart notebook can be switched off in the lobby by groups who want to track cards by hand. Manual marks (✗ / ? / ✓) always work on top.

---

## Rules implemented (classic deduction rules)

- 6 suspects, 6 weapons (random from a pool of 17 each game), 9 rooms → 18 cards dealt round-robin (some players may get one extra).
- On your turn: **roll two dice** and move up to that many squares; entering a room ends the move. You can't walk through rooms, and you can't stop on an occupied hallway square.
- **Secret passages** between opposite corners (Study ↔ Kitchen, Pool ↔ Lounge) replace the roll.
- **Suggest** only in the room you just entered. The named suspect and weapon are moved into that room. A player pulled in this way may suggest there at the start of their next turn without moving.
- **Who answers** (lobby option, default "pick one player"):
  - **Pick one player:** the suggester asks about **two cards**: room + suspect, room + weapon, or suspect + weapon (the room is always the one they stand in), and picks one opponent to ask. Only the named suspect/weapon is pulled into the room. Everyone sees who asked whom and the two cards. If that player holds neither, everyone learns it (popup + log). If they hold one or more, they privately show exactly one to the asker, and everyone else gets a popup that a card was shown, never which card.
  - **Round the table (classic):** clockwise until the first player who can disprove it shows one card privately.
- Bots pick whom to ask: Sharp bots ask the player who could still hold the most of the named cards. In pick-one mode, even Easy bots use the public "has none" answers.
- **Accuse** any time on your turn (any room). Wrong → you're out but keep showing cards, and you see the envelope privately. Last active detective wins by default.

---

## Board

```
 Study   │ Library  │ Lounge        19×19 grid. A 3×3 grid of equal 5×5 rooms,
─────────┼──────────┼─────────      Hall in the middle as the hub (a door on each side).
 Garden  │   Hall   │ Dining        2-wide hallways between rooms.
─────────┼──────────┼─────────      Every other room has 2 doors, centred on the sides
 Pool    │ Basement │ Kitchen       that face the hallways. Same layout rotated 90°.
```

Every room is 3 steps from its nearest neighbour; corner-to-corner trips use the secret passages. A 400-game bot simulation: median 26 turns per game, 82% of rolls end in a room. The sealed envelope (Who? / What? / Where? with how many cards are still possible) sits at the top of the notebook.

**Moving:** tap a glowing room to enter it. Tap any other room (👣) to walk to the reachable square closest to it. Entering a room opens the suggestion picker.

**Layout:** on a phone the game is one screen with no page scroll: top bar · players · turn card · board, and a bottom nav (Board / Notebook / Cards / Log) with a +N badge when the notebook learns something. Rolling jumps back to the board. On desktop and landscape screens the board fills the height on the left, with players, turn card and notebook beside it.

**Art** (from the Android app, resized to WebP, ~490 KB total) lives in `assets/lastevidence/`:
`suspects/<id>.webp` (portrait tokens), `rooms/<id>.webp` (room tiles), `weapons/<id>.webp` (weapon tokens and cards), `house.webp` (home screen, hub tile).

Movement is a **BFS over a graph** of rooms and hallway squares. Room nodes connect only to their doorway squares, and BFS doesn't expand out of a room it entered, so rooms are end points. `computeReach` = BFS limited to the roll, minus the start node and occupied squares.

---

## Deduction engine (`knowledge(game, viewer, smart)`)

It uses only what the viewer legitimately knows: their hand, cards shown to or by them, who passed and who showed on every suggestion, and hand sizes. It repeats these rules until nothing changes:

1. A card owned by P → everyone else lacks it.
2. A player who passed lacks all three suggested cards.
3. "Q showed someone a card from {a,b,c}": remove cards Q lacks → if one is left, Q owns it.
4. All of P's cards are known → P lacks every other card.
5. Every player lacks a card → it's in the envelope.
6. All but one card of a category are owned → the last one is in the envelope.
7. The envelope card of a category is known, and only one player can hold another card of it → they own it.

The same function powers the notebook and the bots (**Sharp** = all rules, **Easy** = own hand, cards shown to them, and their own "nobody could disprove"). A simulation of 100 bot-only games (2–6 players) checks that it never marks a wrong owner or envelope card, never leaks a hand or the solution, and that every game ends.

---

## Network messages

| Direction | Message |
| --- | --- |
| guest → host | `join {name, token}`, `act {kind: roll / passage / move / suggest / show / accuse / end}`, `leave` |
| host → guest | `state {view}` (lobby or per-player game view), `error {message, soft}` |

Reconnect re-seats by `token` (or a unique disconnected name). If the player who must refute is offline, the host shows a card for them. The host can skip an away player's turn.

Peer prefix: `lastevidencehost-`.
