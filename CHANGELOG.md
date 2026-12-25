# Changelog

## 0.1.0

- Extracted the complete UI component library from `SXP-Simon/shiori` (`main` @ `eb033f9`) with zero visual or aesthetic changes.
- Bundled the 4 original fonts (`PlayfairDisplay-Variable.ttf`, `PlayfairDisplay-Italic-Variable.ttf`, `LXGWWenKaiLite-Regular.ttf`, `LXGWWenKaiLite-Medium.ttf`).
- Included all 4 `BotanicalPalette` themes (`celadon`, `iris`, `coralRose`, `azure`) with light surfaces and obsidian neutral dark mode (`#08080A`).
- Decoupled all inline screen components (hero carousel, ranking cards, vine timeline, detail arch header, season strip, expandable text, episode pill grid, search & filter panel, glass bottom sheets, empty states & skeletons, and responsive theater workbench chrome) into pure UI widgets with zero network/media/storage plugin dependencies.
- Added an offline-ready interactive showcase app in `example/` and comprehensive unit/widget tests.
