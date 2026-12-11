# Minigames — Architecture overview

ITCH Link: [https://cgarnik.itch.io/minigames”](https://cgarnik.itch.io/minigames”)

**Play:** [https://myminigames.netlify.app/](https://myminigames.netlify.app/)

A collection of **single-file browser games** with **real-time multiplayer** and **no game server**. Static host (Netlify) + PeerJS WebRTC. Shared lobby chrome in `[shared/](shared/README.md)`.

This README is the **project overview**; each game’s MD covers architecture and algorithms in more depth.

---

## Overview

> This repo is a static minigame platform where each title is one HTML file. Multiplayer is **host-authoritative P2P** — the host browser is the room. A shared kit handles lobby, invites, and ICE; each game owns a rules engine. Standouts: Dobble’s **finite geometry deck**, Bullet’s **blaster FSM**, and Cubestacc’s **3D-rules / 2D-view split** without WebGL.

---



## Games (technical map)


| Game             | File                               | Technical highlight                                       | Deep notes                          |
| ---------------- | ---------------------------------- | --------------------------------------------------------- | ----------------------------------- |
| **Hub**          | [index.html](index.html)           | Product surface / discovery                               | —                                   |
| **Dobble**       | [Dobble.html](Dobble.html)         | Projective plane order 7; unique intersection             | [Dobble.md](docs/Dobble.md)         |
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
           Dobble     Last Evidence   Cubestacc    Bullet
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
| Frontend polish    | SVG cubes, editions, mansion board             |
| Product sense      | Wi‑Fi tips, warmup, Debug ICE, seat rejoin     |
| Code organization  | `shared/` kit vs per-game rules                |


---



## How to play (player-facing, short)



### Bullet

Pick a **3-bullet loadout**. Draw → Load → attack when ⚡ fills (5s/cell) → Single / Power / Twin Fusion. Details: [Bullet.md](docs/Bullet.md). · [Play](Bullet.html)

### Cubestacc

Match suit↑ / rank→ / face← on a shared cube STACC. Deck themes in lobby. Details: [Cubestacc.md](docs/Cubestacc.md). · [Play](Cubestacc.html)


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

**Dobble** · [Dobble.html](Dobble.html)

![Dobble mobile 1](Pics/Mobile/dobble1.png)![Dobble mobile 2](Pics/Mobile/dobble2.png)

### Desktop

**Hub** · [index.html](index.html)

![Hub desktop 1](Pics/Desktop/dashboard1.png)![Hub desktop 2](Pics/Desktop/dashboard2.png)

**Bullet** · [Bullet.html](Bullet.html)

![Bullet desktop 1](Pics/Desktop/bullet1.png)![Bullet desktop 2](Pics/Desktop/Bullet2.png)![Bullet desktop 3](Pics/Desktop/Bullet3.png)

**Cube** · [Cubestacc.html](Cubestacc.html)

![Cube desktop 1](Pics/Desktop/cube1.png)![Cube desktop 2](Pics/Desktop/Cube2.png)![Cube desktop 3](Pics/Desktop/Cube3.png)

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
  assets/icons/       # SVGs (e.g. bullet.svg)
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

