# Word Odyssey Long-Term Roadmap Design

## Context

Word Odyssey currently has a runnable Godot 4 MVP with:

- Character creation
- Beginner route selection
- Chapter 1 dialogue
- Vocabulary battle
- Result screen
- Home screen
- JSON vocabulary, quest, and story data
- Local save/load
- Automated Godot headless tests

The next phase is not a single feature. It is a long-term product direction for turning the MVP into an original pixel RPG vocabulary-learning game.

## Product Positioning

Word Odyssey should become an **original cozy pixel RPG + English learning long-term progression game**.

The game should feel warm, explorable, and habit-forming. The player should not feel like they are only using a vocabulary app with a skin. The core loop should be:

```text
Explore village/region -> meet NPC -> accept learning quest -> study words -> battle/dungeon -> review -> collect spirits -> unlock chapters/routes
```

Interface language remains Chinese. English learning content remains English where useful:

- English words
- phonetics
- examples
- skill names
- route identifiers such as CET4, CET6, IELTS, TOEFL

## Visual Direction

The visual direction is **original pastoral pixel RPG with block-like terrain depth**.

This direction can be inspired by the broad appeal of cozy farming RPGs and block-based exploration games, but must not copy protected characters, maps, UI, icons, music, names, or assets from existing commercial games.

### Visual Principles

- **Original assets only.** No direct use of commercial game sprites, maps, UI frames, characters, or logos.
- **2D pixel characters and NPCs.** Cute readable proportions, clear silhouettes, simple directional animation.
- **Top-down exploration maps.** Village, forest, academy, canyon, tower, port, and council regions.
- **Block-like terrain layering.** Use stepped grass, stone platforms, raised paths, bridges, water edges, cliffs, and tile height cues to create spatial depth.
- **Readable learning UI.** Pixel decoration must not hide words, examples, answer choices, or feedback.
- **Pixel UI language.** Wood signs, parchment panels, pixel borders, route badges, compact status bars.
- **Crisp scaling.** Use a low logical pixel resolution such as 320x180 or 480x270 and scale cleanly to 1280x720.

### V1 Visual Target

The first visual upgrade should transform the current MVP screens into a convincing game prototype:

- Pixel main menu with village background
- Pixel route selection screen
- New beginner village dialogue screen
- Forest clearing battle screen
- Player, NPC, and Mist Monster placeholder pixel sprites
- Pixel result/home panels
- Unified palette, font, and panel style

## Version Roadmap

The project should progress by versions, not by attempting the final game at once.

### V1: Pixel Visual Remake

Goal: make the current MVP look like a real game prototype.

Scope:

- Replace plain UI screens with pixel-styled screens.
- Add original pixel backgrounds for main menu, route select, dialogue, battle, result, and home.
- Add placeholder pixel sprites for player, village elder, Mist Monster, and optional word spirit.
- Add a shared pixel UI theme.
- Keep existing gameplay flow unchanged.

Acceptance:

- Existing MVP flow still works.
- Automated tests still pass.
- Visual quality is clearly improved for demo use.

### V2: Map, NPC, and Quest Interaction

Goal: replace pure scene-button progression with exploration.

Scope:

- Add top-down beginner village map.
- Add player movement.
- Add village elder NPC.
- Add task trigger zones.
- Add route signs and forest entrance.
- Add quest panel and active objective display.

Acceptance:

- Player can walk to the village elder.
- Player can accept the first quest.
- Player can walk to a battle entrance and enter Mist Monster battle.

### V3: Learning System Expansion

Goal: make the game usable as a daily learning tool.

Scope:

- Today review entry.
- Mistake book.
- Favorites.
- Daily goals.
- Learning statistics.
- Stage test for chapter completion.
- Review reminder UI.

Acceptance:

- Player can complete new learning, review due words, inspect mistakes, favorite words, and take a stage test.

### V4: Six Route Chapter Framework

Goal: build the long-term course and content structure.

Routes:

- Beginner Academy: high-school/basic vocabulary, 1000 words target.
- CET4 Forest: CET4 high-frequency vocabulary, 4500 words target.
- CET6 Canyon: abstract vocabulary, academic reading, long sentence words, 6000 words target.
- Postgraduate Tower: postgraduate English reading, translation, cloze, 5500 words target.
- IELTS Port: speaking/listening/scenario vocabulary, 7000 words target.
- TOEFL Council: academic lecture and integrated expression vocabulary, 8000 words target.

Scope:

- At least 6 chapters.
- At least 6 bosses.
- At least 30 main quests.
- At least 20 side quests.
- One stage test per chapter.
- Data-driven chapter and route loading.

Acceptance:

- Player can select each route and enter its chapter shell.
- Boss, quest, and vocabulary theme data load from JSON.

### V5: AI and Exam Dungeons

Goal: add graduation-project highlight systems without making the base game network-dependent.

Scope:

- AI NPC free practice.
- IELTS speaking interview simulation.
- CET4/CET6 exam simulation dungeons.
- Postgraduate reading challenge dungeon.
- AI explanations for wrong answers.
- AI translation/writing feedback.

Rules:

- AI features must be optional.
- Core story, learning, battle, review, and save flow must remain offline-playable.
- Exam dungeons should use fixed scoring rules first; AI provides feedback and explanation.

Acceptance:

- Player can use AI practice when enabled.
- Game remains usable when AI is disabled or unavailable.

### V6: Collection and Long-Term Progression

Goal: improve retention and RPG growth.

Scope:

- Word spirit collection.
- Spirit passive effects.
- Achievement titles.
- Infinite challenge.
- Boss rematch.
- Leaderboard interface placeholder.

Acceptance:

- Learning progress unlocks spirits, titles, and long-term goals.
- Infinite challenge and rematch use existing vocabulary/review systems.

## Core Systems

### Map Exploration System

Top-down maps should contain NPCs, signs, review points, dungeon entrances, and story triggers. The first map is the beginner village.

Later maps:

- CET4 Forest
- CET6 Canyon
- Postgraduate Tower
- IELTS Port
- TOEFL World Council

### NPC and Story System

NPC dialogue should be JSON-driven. Every story quest must include a learning goal. AI NPC dialogue can be added later, but fixed scripted dialogue remains the source of truth for main story progression.

### Vocabulary and Learning System

All vocabulary remains JSON-managed. Every word must include:

- id
- spelling
- phonetic
- Chinese meaning
- English example
- Chinese example
- audio path
- route
- theme
- difficulty

Learning features:

- new word learning
- multiple-choice questions
- spelling questions
- listening questions
- reading questions
- translation prompts
- review scheduling
- mistake book
- favorites
- stage tests

### Battle and Dungeon System

Battle remains answer-driven. Skills trigger only when the player answers learning questions.

Boss rules:

- Every boss has a vocabulary theme.
- Every boss has required word groups.
- No pure grind levels.
- Wrong answers should teach: show correct answer, examples, and optionally explanation.

Dungeon types:

- daily challenge
- stage test
- exam simulation
- boss rematch
- reading dungeon
- listening dungeon
- speaking dungeon

### Review and Mistake System

Review continues to use intervals:

```text
1, 3, 7, 15, 30 days
```

Wrong words enter mistake book. Favorite words enter favorites. Stage tests should recommend reviewing due/mistake words first.

### Growth and Achievement System

Track:

- level
- experience
- vocabulary count
- accuracy
- listening
- reading
- memory
- streak
- chapter progress
- route progress
- titles
- spirit collection

Achievements:

- 7-day streak
- 30-day streak
- mastered 1000 words
- mastered 3000 words
- mastered 5000 words
- route completion
- all route completion

### Word Spirit System

Word spirits are collectable companions unlocked by learning themed word groups.

Examples:

- Memory Spirit: boosts review rewards.
- Forest Spirit: gives one hint in CET4 battles.
- Sentence Spirit: helps with long-sentence challenges.
- Port Spirit: boosts speaking/listening practice rewards.

Spirit effects must remain light and not replace learning.

### AI and Exam System

AI is used for:

- NPC free dialogue
- speaking practice
- translation feedback
- wrong-answer explanation
- writing feedback

AI is not required for:

- core story progression
- fixed vocabulary learning
- review scheduling
- saves
- battle completion

## Data Architecture

The current MVP reads data directly from individual files. Long-term development should move toward a central registry.

Recommended structure:

```text
data/
  vocabulary/
    beginner.json
    cet4.json
    cet6.json
    postgraduate.json
    ielts.json
    toefl.json
  chapters/
    chapter_01.json
  quests/
    chapter1_main.json
    chapter1_side.json
  story/
    chapter1_intro.json
  npcs/
    beginner_village.json
  maps/
    beginner_village.json
  bosses/
    mist_monster.json
  spirits/
    memory_spirit.json
```

Recommended services:

- `DataRegistry`: loads vocabulary, quests, NPCs, maps, chapters, bosses, and spirits.
- `SceneRouter`: centralizes scene changes and payloads.
- `LearningService`: quiz generation, answer evaluation, reviews, mistakes, favorites, tests.
- `QuestService`: unlocks, objectives, progress, rewards.
- `BattleService`: battle setup, turn state, boss behavior, result statistics.
- `SaveService`: save/load, save version migration, corrupted save recovery.
- `AIService`: optional AI integrations.

## Save Architecture

Future saves should include a version number:

```json
{
  "save_version": 2,
  "player": {},
  "progress": {},
  "learning": {},
  "map": {},
  "quests": {},
  "spirits": {}
}
```

This allows adding map position, quest state, and spirits without breaking old MVP saves.

## Immediate Next Implementation Recommendation

The next implementation should be **V1 Pixel Visual Remake**, not a large feature expansion.

Reason:

- The current MVP already proves the learning loop.
- The weakest part is visual presentation.
- A strong pixel presentation makes the project feel like a game and improves graduation-demo value.
- Map/NPC/AI systems will benefit from having a visual language first.

V1 should not introduce complex map movement yet. It should upgrade presentation while keeping the current functional flow stable.

## Non-Goals for V1

V1 Pixel Visual Remake should not implement:

- free-roaming movement
- AI NPC
- full six-route data
- large vocabulary imports
- multiplayer
- ranking backend
- procedural generation

Those belong to later roadmap versions.

## Testing Expectations

Each version must preserve:

- automated Godot headless test pass
- vocabulary schema validation
- quest learning-goal validation
- boss theme validation
- save/load validation
- scene load validation

Visual versions should also add:

- scene open checks
- screenshot or manual visual verification notes
- UI text overflow checks where feasible

## V1 Implementation Notes

V1 now uses reusable draw-based pixel components:

- `PixelBackground` for original pixel village, route field, dialogue, battle, result, and home backdrops.
- `PixelPanel` for crisp parchment-style UI containers.
- `PixelSprite` for placeholder player, elder, Mist Monster, and word spirit sprites.

The placeholder art is intentionally original and lightweight. Later versions can replace these draw-based components with imported Aseprite/LibreSprite assets without changing the learning, battle, save, or quest systems.

## Current Constraints

The workspace is a git repository with GitHub remote configured. V1 work should stay on a feature branch until reviewed or merged.

Godot 4.7 stable is installed locally under:

```text
tools/godot/
```
