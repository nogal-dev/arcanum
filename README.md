# Arcanum

An incremental ARPG about a wandering mage who sets out to master every element and every form of magic.

The full design lives in the shared design doc. This repository holds the playable prototype and design prototypes.

## Layout

- `src/` – the game prototype in TypeScript (arena, spells, combos, skill tree). `src/index.html` is the page template.
- `prototypes/spell-tree/` – standalone prototype of the element and form trees (mastery, level choices, deep mastery). Open `index.html` in a browser; no build needed.

## Building the game

Requires Node.js 18 or newer.

```
npm install
npm run build
```

This type-checks the code (`npm run check` does only that) and writes a single self-contained page to `dist/index.html`. Open it in a browser to play.

## Current state

The game in `src/` is the early wave-based prototype: four elements, five shapes, gold and a radial skill tree. The next version replaces waves and gold with mastery, experience and a small world, following the spell tree prototype and the design doc.
