# Word Odyssey MVP Design

## Context

Word Odyssey is a Godot 4 single-player RPG vocabulary learning game. The first implementation milestone is a playable vertical-slice MVP, not the full long-term game.

The MVP uses Chinese interface text with English learning content. Menus, story prompts, feedback, and system messages are in Chinese. Words, examples, skill names, and exam route identifiers keep English where appropriate.

The current workspace only contains `AGENTS.md`. The Godot project, scenes, scripts, data files, and tests need to be created from scratch.

## Goal

Build a runnable Godot 4 MVP that proves the core learning loop:

```text
启动页 -> 创建角色 -> 选择学习路线 -> 新手村剧情 -> 单词战斗 -> 战斗结算 -> 本地存档 -> 回到主界面继续
```

The MVP should be usable as a graduation-project demo and as a stable base for later chapters, larger vocabularies, AI NPC dialogue, exam dungeons, and collection systems.

## Non-Goals

The MVP will not implement a free-roaming map, multiplayer, AI-generated dialogue, voice recognition, full exam simulation, global rankings, or all route vocabularies.

The MVP will not attempt to ship thousands of production vocabulary entries. It will include a small curated sample with the same schema expected by future full vocabularies.

The MVP will not build a complex combat system. Learning accuracy and review behavior are more important than combat depth.

## Architecture

The project is a Godot 4 application with data-driven scenes and JSON content.

Recommended structure:

```text
assets/
  audio/
  effects/
  images/
data/
  quests/
  story/
  vocabulary/
docs/
  spec/
  design/
  superpowers/specs/
scenes/
  battle/
  dialogue/
  login/
  ui/
  world/
scripts/
  battle/
  learning/
  player/
  save/
tests/
project.godot
AGENTS.md
```

Core modules:

- `scripts/learning/`: load vocabulary JSON, validate required word fields, generate quiz questions, calculate review intervals.
- `scripts/battle/`: manage battle state, current question, answer validation, damage, result summary.
- `scripts/save/`: read and write local save JSON at `user://save_game.json`.
- `scripts/player/`: hold player profile, route, level, experience, and learning statistics.
- `scenes/ui/`: main menu, role creation, route selection, home, and result views.
- `scenes/dialogue/`: first chapter dialogue driven by story JSON.
- `scenes/battle/`: Mist Monster battle scene driven by vocabulary and quest data.

## MVP Flow

### 1. Main Menu and Character Creation

The first screen shows:

- Game title: `Word Odyssey 单词奇旅`
- New character name input
- `开始旅程`
- `继续游戏`, enabled only when a local save exists

Creating a character initializes the player with level 1, 0 experience, empty word records, empty mistake book, empty favorites, and no completed quests.

### 2. Route Selection

The route screen supports the long-term route model but only enables MVP content:

- Enabled: `新手学院`, using beginner vocabulary and chapter 1.
- Disabled/locked preview: `CET4`, `CET6`, `考研英语`, `IELTS`, `TOEFL`.

Selecting a route writes the route id to the active player state and continues into the first chapter.

This keeps the first playable milestone focused on one complete route. The locked route cards remain visible so the UI and data model still reflect the long-term exam-route plan.

### 3. First Chapter Dialogue

The first chapter is `失落的新手村`.

The dialogue scene loads a story JSON file and presents the village elder's request. The quest must include a learning goal:

```text
掌握 memory / remember / forget / recall / knowledge 等记忆主题词。
```

The dialogue ends by starting the Mist Monster battle.

### 4. Vocabulary Battle

The first boss is `Mist Monster`.

The battle uses multiple-choice vocabulary questions. The player casts `Fireball` by choosing the correct Chinese meaning for an English word.

Rules:

- Each round selects one word from the active quest's required vocabulary.
- A question shows spelling, phonetic, and answer options.
- The correct answer is the word's Chinese meaning.
- Distractors are selected from other vocabulary entries and must not duplicate the correct answer.
- Correct answer: boss loses HP, player gains experience, the word's correct count increases, and mastery progresses.
- Wrong answer: skill fails, the word's wrong count increases, and the word enters the mistake book.
- Every answered word receives or updates a review schedule.
- Boss defeat opens the result scene.

The MVP can use fixed values such as:

- Player HP: 30
- Boss HP: 25
- Correct answer damage: 10
- Wrong answer damage: 0
- Experience per correct answer: 10

These values should be centralized so later balancing does not require editing UI code.

### 5. Result and Save

The result scene shows:

- Battle outcome
- Words practiced
- Correct count
- Wrong count
- Accuracy
- Experience gained
- Mistake book additions
- Next review dates

The result scene writes the updated player state to `user://save_game.json` and then returns to a simple home screen.

### 6. Home Screen

The MVP home screen shows:

- Player name
- Current route
- Level and experience
- Current chapter/quest
- Learned word count
- Mistake word count
- Continue button

This screen is intentionally simple. It proves persistence and gives the player a stable place to resume.

## Data Design

### Vocabulary JSON

Vocabulary is stored under `data/vocabulary/`.

Example:

```json
{
  "route_id": "beginner",
  "route_name": "新手学院",
  "exam_type": "高中核心词",
  "words": [
    {
      "id": "beginner_memory_001",
      "spelling": "memory",
      "phonetic": "/ˈmeməri/",
      "meaning_zh": "记忆；回忆",
      "example_en": "The old book brought back a warm memory.",
      "example_zh": "那本旧书唤起了一段温暖的回忆。",
      "audio": "res://assets/audio/words/memory.ogg",
      "theme": "memory",
      "difficulty": 1
    }
  ]
}
```

Required word fields:

- `id`
- `spelling`
- `phonetic`
- `meaning_zh`
- `example_en`
- `example_zh`
- `audio`
- `theme`
- `difficulty`

The loader must reject or report entries missing examples because the project rules require every word to include examples.

### Quest JSON

Quest files are stored under `data/quests/`.

Example:

```json
{
  "id": "chapter1_main_001",
  "title": "找回村长的记忆",
  "chapter": 1,
  "learning_goal": "掌握 memory/remember/forget/recall/knowledge 等记忆主题词",
  "required_word_ids": [
    "beginner_memory_001",
    "beginner_memory_002"
  ],
  "battle_id": "battle_mist_monster"
}
```

Every quest must include `learning_goal`.

### Story JSON

Story files are stored under `data/story/`.

The first story file should include the chapter id, dialogue speaker names, Chinese dialogue text, optional highlighted English terms, and the next scene/battle transition.

### Save JSON

The game saves to `user://save_game.json`.

Recommended shape:

```json
{
  "player": {
    "name": "词语守护者",
    "route_id": "beginner",
    "level": 1,
    "experience": 0
  },
  "progress": {
    "chapter": 1,
    "current_quest_id": "chapter1_main_001",
    "completed_quests": []
  },
  "learning": {
    "word_records": {
      "beginner_memory_001": {
        "correct_count": 1,
        "wrong_count": 0,
        "review_stage": 1,
        "next_review_at": "2026-06-22"
      }
    },
    "mistake_word_ids": [],
    "favorite_word_ids": []
  }
}
```

## Review System

The MVP uses fixed Ebbinghaus-style intervals:

```text
1, 3, 7, 15, 30 days
```

For each answered word:

- If the word has no review record, set `review_stage` to `1` and schedule `now + 1 day`.
- If answered correctly and already has a stage, advance to the next interval until capped at 30 days.
- If answered incorrectly, keep or reset to the first interval and add the word to the mistake book.

The MVP only needs to calculate and persist review schedules. A full daily review calendar UI is outside this milestone.

## UI Direction

Use a flat fantasy style with Chinese UI labels and restrained visual treatment.

Guidelines:

- Dark readable background.
- Gold/green highlights for progress and successful learning actions.
- Simple panels with clear hierarchy.
- No decorative overload in the MVP.
- Buttons should be large enough for desktop testing and classroom demonstration.
- Learning content must show the English word and examples clearly.

## Error Handling

Vocabulary loading:

- If a vocabulary file cannot be loaded, show a Chinese error message and block route start.
- If a word lacks required fields, log the word id and skip or reject the route.

Save loading:

- If no save exists, hide or disable `继续游戏`.
- If the save is corrupt, show a recoverable message and allow starting a new game.

Question generation:

- If there are not enough distractors, use available words and do not duplicate options.
- If a quest references missing word ids, show a developer-facing log message and block battle start.

## Testing

Automated tests should cover core non-visual logic where feasible:

- Vocabulary JSON loads successfully.
- Each word includes spelling, phonetic, Chinese meaning, English example, Chinese example, and audio path.
- Quiz generation includes one correct answer and unique distractors.
- Answer evaluation updates correct/wrong counts.
- Wrong answers enter the mistake book.
- Review scheduling advances through `1/3/7/15/30`.
- Save data can be written and read back.

Manual acceptance demo:

1. Start a new game.
2. Create a character.
3. Select `新手学院`.
4. Read the first village dialogue.
5. Enter Mist Monster battle.
6. Answer at least one question correctly and one incorrectly.
7. Defeat the boss.
8. Confirm result screen statistics.
9. Confirm local save exists.
10. Relaunch or return to menu and continue from save.

## Acceptance Criteria

The MVP is accepted when:

- The Godot 4 project opens and runs.
- A player can create a character.
- A player can choose at least `新手学院`.
- Vocabulary JSON loads from `data/vocabulary/`.
- Every loaded word has spelling, phonetic, Chinese meaning, English example, Chinese example, and audio path.
- The first story quest includes a learning goal.
- The Mist Monster battle asks vocabulary questions and resolves answer correctness.
- Correct and wrong answers update learning records.
- Wrong words enter the mistake book.
- Review dates are calculated and saved.
- Local save/load works through `user://save_game.json`.
- The full vertical slice can be demonstrated from new game to saved result.

## Implementation Notes

Prefer small scripts with clear responsibilities. Avoid embedding vocabulary or quest data directly into scene scripts. Keep combat constants and review intervals centralized.

The first implementation should be test-first for logic scripts where the Godot testing setup allows it. If Godot unit-test tooling is not available in the environment, create lightweight validation scripts or test scenes and document manual verification output.
