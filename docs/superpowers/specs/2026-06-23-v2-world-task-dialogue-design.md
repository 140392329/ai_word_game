# V2 World Task Dialogue Design

## Goal

Turn the beginner village world from a simple scene gateway into a small quest hub. The player must talk to the village elder first, then the forest entrance unlocks the existing chapter dialogue and battle flow.

## Scope

This is a continuation of the current V2 branch. It does not add a full quest system, map persistence, inventory, AI NPCs, or new vocabulary content.

The target flow is:

```text
World -> forest entrance before elder -> locked hint
World -> elder interaction -> NPC dialogue panel + quest unlock
World -> forest entrance after elder -> Dialogue.tscn
```

## Player Experience

The world scene gains a pixel dialogue panel. When the player presses interact near the elder, the panel opens with:

- Speaker: 村长
- Text: a short Chinese quest briefing that includes `word fragments` and the memory theme.

After this interaction, the quest panel updates from “先与村长交谈” to “前往森林入口”. If the player tries the forest entrance before talking to the elder, the game shows a locked hint instead of entering the dialogue scene.

## Architecture

Keep the implementation local to the world scene:

- `World.gd` owns the temporary world quest state `elder_briefing_complete`.
- `World.gd` exposes pure methods for tests:
  - `interaction_outcome(interaction_id, elder_done)`
  - `objective_text(elder_done)`
- `World.tscn` adds the dialogue panel nodes.

No save schema change is required. The elder briefing state is session-local for this slice; persistent world quest state belongs to a later V2/V3 task.

## Acceptance

- World scene contains `DialoguePanel`, `DialogueSpeakerLabel`, `DialogueTextLabel`, and `DialogueCloseButton`.
- Forest interaction before elder briefing returns a locked message and no destination.
- Elder interaction returns a dialogue message and marks the briefing as complete.
- Forest interaction after elder briefing returns `res://scenes/dialogue/Dialogue.tscn`.
- Objective text changes based on briefing state.
- Existing headless tests pass.

## Non-Goals

- No persistent quest flags yet.
- No branching NPC dialogue tree.
- No AI-generated text.
- No new battle or vocabulary behavior.
