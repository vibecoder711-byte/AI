# Bonk a Blob

Bonk a Blob is a Roblox creature-collection game: bonk cute blobs, collect species, earn Goo, and grow a personal garden. This repository contains the first playable prototype, built with Luau and Rojo.

## Prototype features

- A generated starter plaza with blob pop-up holes and garden plots
- A server-created bonk hammer and server-validated bonking
- Seven original blob species across four rarity tiers
- Goo rewards, a collection count, and per-species collection counts
- A small client HUD with bonk and discovery feedback

## Open in Roblox Studio

1. Install [Rojo](https://rojo.space/) and open Roblox Studio.
2. From this folder, run `rojo serve`.
3. In Studio, connect the Rojo plugin to the running server and sync the project.
4. Press **Play** to try the prototype.

The world and hammer are created by the server at runtime. Data is not saved between sessions yet; persistent data should be added after the gameplay and economy are tuned.

## Project layout

- `src/server/Main.server.lua` builds the world and runs the authoritative game loop.
- `src/client/HUD.client.lua` creates the player HUD and displays server feedback.
- `default.project.json` maps the source files into Roblox services.
