# Word Odyssey MVP Acceptance

## Functional Acceptance

- Player can create a character.
- Player can choose `新手学院`.
- Locked route cards are visible for CET4, CET6, 考研英语, IELTS, and TOEFL.
- Vocabulary loads from `data/vocabulary/beginner.json`.
- Every vocabulary word includes spelling, phonetic, Chinese meaning, English example, Chinese example, audio path, theme, and difficulty.
- Chapter 1 quest includes a learning goal.
- Chapter 1 boss has an explicit vocabulary theme.
- Quest required words exist in the beginner vocabulary and match the boss theme.
- Mist Monster battle asks vocabulary questions.
- Correct answers damage the boss and add experience.
- Wrong answers enter the mistake book.
- Review dates are calculated with 1, 3, 7, 15, and 30 day stages.
- Local save writes to `user://save_game.json`.
- Continue game reads the saved player state.
- MVP scenes load: main menu, route selection, dialogue, battle, result, and home.

## Verification Evidence

Automated verification command:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected output:

```text
ALL TESTS PASSED
```

Headless project open check:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected result:

```text
Exit code 0 with no fatal scene or script errors.
```

Manual demo path:

```text
New game -> character creation -> 新手学院 -> chapter dialogue -> Mist Monster battle -> result -> save -> home
```

## V1 Pixel Visual Acceptance

- Main menu includes a pixel village background.
- Route select includes pixel route signage and locked route previews.
- Dialogue scene includes village background and elder sprite placeholder.
- Battle scene includes forest clearing background, player sprite placeholder, and Mist Monster sprite placeholder.
- Result and home screens use pixel UI panels.
- All MVP scenes include `PixelBackground` and `ContentPanel`.
- Automated tests pass after the visual remake.

## Current Limitations

- The MVP includes a small sample vocabulary set, not a full exam vocabulary.
- Audio file paths are present in vocabulary data, but actual pronunciation files are placeholders for a later asset pass.
- Free-roaming map movement, AI NPC dialogue, exam simulations, and rankings are outside this MVP.
- Visual assets in V1 are draw-based placeholders and should be replaced with hand-made pixel art in later asset passes.

## V2 World Slice Acceptance

- Beginner route enters `World.tscn`.
- World scene includes player, elder interaction area, forest entrance area, objective label, and hint label.
- Player movement input actions exist for WASD and arrow-key style movement.
- Interact action exists for E, Enter, and Space.
- Elder interaction displays the learning goal.
- Forest entrance interaction routes to chapter dialogue.
- Existing MVP learning, battle, result, and save tests still pass.

## V2-2 World Task Dialogue Acceptance

- World scene includes a pixel NPC dialogue panel.
- Forest entrance is locked before the player talks to the village elder.
- Village elder interaction opens a dialogue panel and completes the local briefing state.
- After elder briefing, forest entrance routes to chapter dialogue.
- World objective text changes from elder briefing to forest entrance.
