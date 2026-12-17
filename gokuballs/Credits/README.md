# Credits — Godot 4.x

This folder is designed to be copied directly into the root of a Godot project.

## Included
- `Credits.tscn` — ready-to-run credits scene
- `Credits.gd` — automatically scrolling credits script
- `SFC Tighttree Sub.ttf` — the supplied display font

## Install
1. Copy this entire `Credits` folder into your project's root.
2. In Godot, open `res://Credits/Credits.tscn` and run it.
3. Instance this scene when your game reaches its credits.

The scene and script explicitly reference `res://Credits/...`, matching this folder name.

## Controls and tuning
- Credits scroll upward automatically.
- Press Enter, Space, or Escape to close the credits scene.
- Select the root `Credits` node to adjust `scroll_speed`, `pause_at_end`, `title_text`, and `subtitle_text`.
- Edit the `CREDITS`, `GUESTS`, and `GUEST_TASKS` arrays in `Credits.gd` to change the text.

## Font license note
The supplied font's accompanying license says free use is for personal use; commercial use requires prior written permission from the author. It also restricts modification and redistribution/publication of the font. The font is included here as supplied for use in a personal project. Check the license and obtain the appropriate permission before using it commercially or distributing the font file with a released project.
