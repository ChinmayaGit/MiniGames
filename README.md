# Minigames — Architecture overview

ITCH Link: [https://cgarnik.itch.io/minigames”](https://cgarnik.itch.io/minigames”)

**Play:** [https://myminigames.netlify.app/](https://myminigames.netlify.app/)

A collection of **single-file browser games** with **real-time multiplayer** and **no game server**. Static host (Netlify) + PeerJS WebRTC. Shared lobby chrome in `[shared/](shared/README.md)`.

This README is the **project overview**; each game’s MD covers architecture and algorithms in more depth.

---

## Overview

> This repo is a static minigame platform where each title is one HTML file. Multiplayer is **host-authoritative P2P** — the host browser is the room. A shared kit handles lobby, invites, and ICE; each game owns a rules engine. Standouts: Dobble’s **finite geometry deck**, Uno’s **stack FSM + reconnect hardening**, and Cubestacc’s **3D-rules / 2D-view split** without WebGL.

---



## Games (technical map)


| Game             | File                               | Technical highlight                                       | Deep notes                          |
| ---------------- | ---------------------------------- | --------------------------------------------------------- | ----------------------------------- |
| **Hub**          | [index.html](index.html)           | Product surface / discovery                               | —                                   |
| **Dobble**       | [Dobble.html](Dobble.html)         | Projective plane order 7; unique intersection             | [Dobble.md](docs/Dobble.md)         |
| **Uno**          | [Uno.html](Uno.html)               | Draw-stack FSM, UNO catch window, NAT/reconnect           | [Uno.md](docs/Uno.md)               |
| **UNO No Mercy** | [UnoNoMercy.html](UnoNoMercy.html) | Equal-or-higher draw stack, 7/0 hands, Mercy @ 25         | [UnoNoMercy.md](docs/UnoNoMercy.md) |
| **Uno Flip**     | [unoflip.html](unoflip.html)       | Dual-face cards + O(1) global flip                        | [UnoFlip.md](docs/UnoFlip.md)       |
| **Cubestacc**    | [Cubestacc.html](Cubestacc.html)   | Sparse 3D cells + painter’s sort + camera yaw             | [Cubestacc.md](docs/Cubestacc.md)   |
| **Bullet**       | [Bullet.html](Bullet.html)         | Blaster FSM: load → timing recharge → Single/Power/Fusion | [Bullet.md](docs/Bullet.md)         |
| **Last Evidence** | [LastEvidence.html](LastEvidence.html) | Mansion deduction: room-graph BFS moves, private refutes, sound auto-notebook | [LastEvidence.md](docs/LastEvidence.md) |


---



## Cross-cutting architecture

```
                    Netlify (static HTTPS)
                            │
              ┌─────────────┼─────────────┐
              ▼             ▼             ▼
           Dobble         Uno/Flip     Cubestacc    Bullet
              └─────────────┬─────────────┘
                            │ shared/kit.js
                            │ PeerJS signaling + STUN/(TURN)
                            ▼
                   Host tab ◄──data channel──► Guests
                   (authoritative state)
```

**Shared decisions**

1. **Host-authoritative** — guests send intents; host validates; `playerView` per seat
2. **Peer ID =** `prefix + roomCode` — many rooms, one public PeerServer
3. **Private hands** — never broadcast full state
4. **Invite UX** — code / `?room=` / QR; Leave strips query so Create returns
5. **Solo path** — same rules, no PeerJS

**Rationale:** Multiplayer was treated as a product constraint (static hosting), so rules engines stay host-safe and easy to reason about.

---



## What each game highlights


| If you care about… | Start here…                                    |
| ------------------ | ---------------------------------------------- |
| Algorithms / CS    | Dobble geometry; Cubestacc cells + paint score |
| System design      | Host authority, projection, reconnect, NAT     |
| Frontend polish    | SVG cubes, editions, optimistic Uno UI         |
| Product sense      | Wi‑Fi tips, warmup, Debug ICE, seat rejoin     |
| Code organization  | `shared/` kit vs per-game rules                |


---



## How to play (player-facing, short)



### Bullet

Pick a **3-bullet loadout**. Draw → Load → attack when ⚡ fills (5s/cell) → Single / Power / Twin Fusion. Details: [Bullet.md](docs/Bullet.md). · [Play](Bullet.html)

### Cubestacc

Match suit↑ / rank→ / face← on a shared cube STACC. Deck themes in lobby. Details: [Cubestacc.md](docs/Cubestacc.md). · [Play](Cubestacc.html)

### Uno Flip

Double-sided deck; **Flip** turns the whole table Light↔Dark. Details: [UnoFlip.md](docs/UnoFlip.md). · [Play](unoflip.html)

### Uno

Match **color** or **number**. Stack +2/+4 (house rules). Call **UNO!** at 2 cards or risk **Caught!**. Details: [Uno.md](docs/Uno.md). · [Play](Uno.html)

### UNO No Mercy

Brutal Uno — stack **+2/+4/+6/+10** (equal or higher), **7** swaps, **0** passes hands, **25+ cards = out**. Details: [UnoNoMercy.md](docs/UnoNoMercy.md). · [Play](UnoNoMercy.html)

### Dobble

Any two cards share **exactly one** symbol — tap it. First empty pile wins. Host picks edition + cards each. Details: [Dobble.md](docs/Dobble.md). · [Play](Dobble.html)

---



## Screenshots



### Mobile

**Hub** · [index.html](index.html)

![Hub mobile 1](Pics/Mobile/dasboard1.png)![Hub mobile 2](Pics/Mobile/dashboard2.png)

**Bullet** · [Bullet.html](Bullet.html)

![Bullet mobile 1](Pics/Mobile/bullet1.png)![Bullet mobile 2](Pics/Mobile/bullet2.png)![Bullet mobile 3](Pics/Mobile/bullet3.png)![Bullet mobile 4](Pics/Mobile/bullet4.png)![Bullet mobile 5](Pics/Mobile/bullet5.png)

**Cube** · [Cubestacc.html](Cubestacc.html)

![Cube mobile 1](Pics/Mobile/cube1.png)![Cube mobile 2](Pics/Mobile/cube2.png)![Cube mobile 3](Pics/Mobile/cube3.png)

**Flip** · [unoflip.html](unoflip.html)

![Flip mobile 1](Pics/Mobile/flip1.png)![Flip mobile 2](Pics/Mobile/flip2.png)![Flip mobile 3](Pics/Mobile/flip3.png)

**Uno** · [Uno.html](Uno.html)

![Uno mobile 1](Pics/Mobile/uno1.png)![Uno mobile 2](Pics/Mobile/uno2.png)

**No Mercy** · [UnoNoMercy.html](UnoNoMercy.html)

![No Mercy mobile 1](Pics/Mobile/NM.png)![No Mercy mobile 2](Pics/Mobile/NM1.png)

**Dobble** · [Dobble.html](Dobble.html)

![Dobble mobile 1](Pics/Mobile/dobble1.png)![Dobble mobile 2](Pics/Mobile/dobble2.png)

### Desktop

**Hub** · [index.html](index.html)

![Hub desktop 1](Pics/Desktop/dashboard1.png)![Hub desktop 2](Pics/Desktop/dashboard2.png)

**Bullet** · [Bullet.html](Bullet.html)

![Bullet desktop 1](Pics/Desktop/bullet1.png)![Bullet desktop 2](Pics/Desktop/Bullet2.png)![Bullet desktop 3](Pics/Desktop/Bullet3.png)

**Cube** · [Cubestacc.html](Cubestacc.html)

![Cube desktop 1](Pics/Desktop/cube1.png)![Cube desktop 2](Pics/Desktop/Cube2.png)![Cube desktop 3](Pics/Desktop/Cube3.png)

**Flip** · [unoflip.html](unoflip.html)

![Flip desktop 1](Pics/Desktop/flip1.png)![Flip desktop 2](Pics/Desktop/flip2.png)![Flip desktop 3](Pics/Desktop/flip3.png)

**Uno** · [Uno.html](Uno.html)

![Uno desktop 1](Pics/Desktop/uno1.png)![Uno desktop 2](Pics/Desktop/uno2.png)

**No Mercy** · [UnoNoMercy.html](UnoNoMercy.html)

![No Mercy desktop 1](Pics/Desktop/NM.png)![No Mercy desktop 2](Pics/Desktop/NM1.png)

**Dobble** · [Dobble.html](Dobble.html)

![Dobble desktop 1](Pics/Desktop/dobble1.png)![Dobble desktop 2](Pics/Desktop/dobbl2.png)

---



## Repo layout

```
MiniGames/
  index.html          # hub
  *.html              # games (root URLs for Netlify)
  docs/               # architecture notes
  Pics/Mobile/        # mobile screenshots
  Pics/Desktop/       # desktop screenshots
  assets/icons/       # SVGs (e.g. flip.svg)
  assets/images/      # reference images
  shared/             # lobby kit (css/js)
```



## Run & deploy

```bash
npx serve .
```

Open `http://localhost:3000/`. Deploy the **whole folder** to Netlify (`index.html`, game HTML, `docs/`, `assets/`, and `shared/`).

**itch.io HTML5 zip:** `./scripts/build-itch.sh` → upload `dist/minigames-itch.zip` (see [ITCH.md](ITCH.md)).

HTTPS matters for WebRTC. Same Wi‑Fi is the most reliable join path; same-ISP different homes often need mobile data or TURN.

---



## Coming soon

More one-file titles (party / co-op). Each gets `.html` + architecture MD + hub tile.

---



## Summary

> “A static P2P minigame lab: shared multiplayer shell, per-game rules engines, and a few algorithms (geometry, effect FSMs, isometric occupancy) that are worth reading in the per-game docs.”

