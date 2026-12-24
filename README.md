# Fantasy Monsters - Scarlet Devil Arc

A Touhou Project–themed mod for **Yu-Gi-Oh! Rogue Duelist**.

> This is a fan-made, unofficial project. Touhou Project, Yu-Gi-Oh!, and Yu-Gi-Oh! Rogue Duelist are the property of their respective rights holders. This project is not affiliated with or endorsed by them. Please check the rights and permissions for third-party artwork, music, and other assets before redistributing them.

## Project contents

The archive contains 152 files, including:

- Mod configuration and gameplay data: `mod.json`, `run.json`, `characters.json`, `packs.json`, `shop.json`, `music.json`, `relics.json`, and `summons.json`
- Custom card definitions, artwork, and Lua scripts
- Custom character and shop artwork
- Music assets and screen/duel music assignments
- Custom rules and the Cirno ice-counter UI
- Script notes and testing documentation

## Installation

1. Download the latest project ZIP from the repository's **Releases** page (once a release is published).
2. Extract the archive.
3. Install the extracted mod folder using the mod installation method supported by your copy of **Yu-Gi-Oh! Rogue Duelist**.
4. Confirm that `mod.json` is located at the root of the installed mod folder.

If the game or mod loader uses a different installation workflow, follow its current documentation.

## Development and testing notes

The archive includes `CARD_SCRIPT_BATCH_035_060_README.txt` and several ICE counter test notes. These describe implementation assumptions and validation limits. Lua block structure was checked, but the notes state that a Lua parser and the EDOPro duel engine were not available for full engine validation. In-game testing is therefore still required.

## Updates

This project is intended to receive further updates. Check the repository's **Releases** and **Changelog** for new versions.

## Credits and rights

See individual assets and source files for project-specific attribution information. Please ensure you have the necessary rights or permissions to redistribute third-party artwork, music, and other included assets.
