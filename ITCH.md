# itch.io build

HTML5 package for [itch.io](https://itch.io/) (see [Uploading HTML5 games](https://itch.io/docs/creators/html5)).

## Build

```bash
./scripts/build-itch.sh
```

Output:

| File | Use |
| --- | --- |
| `dist/minigames-itch.zip` | Upload to itch (browser playable) |
| `dist/itch-cover-suggestion.png` | Optional cover art starting point |

The zip has **`index.html` at the root** (hub), plus every game HTML file, `shared/`, and `assets/`. Screenshot folder `Pics/` is excluded to keep the download small (~464 KB).

## Upload steps

1. Open [itch.io](https://itch.io/) → **Upload new project** (or edit an existing one).
2. **Kind of project:** HTML
3. **Uploads:** upload `dist/minigames-itch.zip`
4. Check **This file will be played in the browser**
5. Embed size (suggested): **1280 × 720** (or `100%` width × `720`)
6. Viewport: enable **Mobile friendly** if available
7. Tags ideas: `html5`, `multiplayer`, `browser`, `cards`, `uno`, `party`, `p2p`
8. Description: link your live Netlify build if you want: https://myminigames.netlify.app/

## Notes

- Multiplayer uses **PeerJS** over the public internet; same Wi‑Fi works best. itch’s HTTPS iframe is fine for WebRTC.
- Room invite links use the itch page URL + `?room=ABCD` when friends open a game from that host.
- External CDNs (PeerJS, Google Fonts) must load in the player’s browser.
