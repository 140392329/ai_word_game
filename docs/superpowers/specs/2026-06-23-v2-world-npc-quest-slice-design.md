# V2 World NPC Quest Slice Design

## Goal

Build the first playable exploration slice for Word Odyssey: a beginner village world scene where the player can walk, inspect the village elder, inspect the forest entrance, and enter the existing chapter dialogue and battle flow.

## Scope

V2 is intentionally a small vertical slice. It adds exploration before the existing learning loop, but does not add full tilemaps, inventory, free quest chains, AI NPCs, or multi-route maps yet.

The playable path becomes:

```text
Main menu -> create/load game -> route select -> beginner village world -> elder interaction -> forest entrance -> chapter dialogue -> battle -> result -> home
```

The old direct scene flow remains structurally compatible. Dialogue, battle, result, save, vocabulary, quest, and story logic continue to use the existing files and services.

## Player Experience

The world scene is a top-down pixel village. The player sees a small field with:

- A controllable Word Keeper sprite.
- A village elder interaction point.
- A forest entrance interaction point.
- An objective label.
- An interaction hint label.

Movement uses keyboard input. The first version supports arrow keys and WASD through Godot input actions. When the player is close to the elder or forest entrance, pressing the interact action triggers behavior:

- Elder: show a short Chinese hint about the missing word fragments and the current learning goal.
- Forest entrance: enter `res://scenes/dialogue/Dialogue.tscn`.

## Architecture

Add world-specific files under `scenes/world/` and `scripts/world/`.

- `scripts/world/world_player.gd` handles movement only.
- `scenes/world/World.gd` handles interaction state and scene routing.
- `scenes/world/World.tscn` composes pixel background, player sprite, elder marker, forest marker, and UI labels.

The world scene depends on existing `game_state` metadata. If no `game_state` exists, it returns to main menu, matching battle and home scene behavior.

## Data Flow

Route selection changes from:

```text
RouteSelect -> Dialogue
```

to:

```text
RouteSelect -> World -> Dialogue
```

No new save schema is required in V2. The map position is not saved yet. This keeps compatibility with existing saves and avoids migration work.

## Input

Add input actions in `project.godot`:

- `move_left`: A, Left
- `move_right`: D, Right
- `move_up`: W, Up
- `move_down`: S, Down
- `interact`: E, Enter, Space

## Visual Direction

Use the existing V1 draw-based pixel component style. The first world map can be built with Control/ColorRect/Panel primitives and existing `PixelSprite` placeholders. Later V2 iterations can replace this with TileMapLayer and imported pixel tiles.

## Acceptance

- `World.tscn` exists and loads.
- `World.tscn` contains `PixelBackground`, `Player`, `ElderArea`, `ForestEntranceArea`, `ObjectiveLabel`, and `HintLabel`.
- `RouteSelect` sends the beginner route to `World.tscn`.
- `World.gd` exposes testable methods for interaction selection and destination resolution.
- Interacting with the elder returns an elder hint message.
- Interacting with the forest entrance resolves to `res://scenes/dialogue/Dialogue.tscn`.
- Input actions for movement and interaction exist.
- Existing MVP tests continue to pass.

## Non-Goals

- No full tilemap editor workflow.
- No collision-heavy map physics beyond simple proximity areas.
- No persistent map position.
- No AI NPC dialogue.
- No new vocabulary or quest content.
- No replacement of the existing battle/result/save systems.

## Testing

Automated headless tests should verify:

- World scene load and required nodes.
- Input actions exist.
- Route select scene has a path toward world.
- World interaction resolution logic returns the correct elder message and dialogue scene path.
- Existing vocabulary, battle, save, and V1 scene visual tests still pass.
