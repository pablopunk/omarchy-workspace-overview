# Omarchy Workspace Peek

Preview your Hyprland workspaces while switching. Works with your mouse too.

![Workspace Peek](preview.png)

## Controls

- Switching workspaces opens the overview automatically.
- Mouse: touch the bottom edge of the focused monitor to open it (or the configured side edge in vertical mode), then click a workspace card to switch there.
- The overview stays open while the pointer is over the cards and hides after it leaves.

## Features

- Recreates tiled and floating layouts from Hyprland geometry, including columns scrolled out of view.
- No chrome: transparent cards with no wallpaper or dimming — only the focused window gets an accent border, tracking live focus.
- Click any window tile to focus it directly; clicking empty card space switches to that workspace.
- Stays open while you keep working: any window or workspace action resets the auto-hide countdown; it only closes after a quiet spell.
- Horizontal row or vertical column: choose vertical in the settings for a side-centered column, on the left or right.
- Shows current wallpaper and theme styling, with the focused workspace highlighted.
- Follows the focused monitor and avoids a bottom-positioned bar (or a side-positioned bar in vertical mode).
- Captures one still thumbnail per window; no live capture or idle GPU work.

## Install

```sh
omarchy plugin add https://github.com/pablopunk/omarchy-workspace-overview.git --enable
```

Requires Omarchy Quattro with Hyprland and Quickshell. There are no external dependencies.

## Configure

Click the Workspace Peek icon in the bar. Changes apply immediately.

If you installed an earlier version, add the icon with:

```sh
omarchy plugin enable pablopunk.workspace-overview --section right
```

Settings are saved on the widget's entry in `~/.config/omarchy/shell.json`, so they survive plugin updates. Removing the icon from the bar resets them to the defaults.

| Key | Default | Meaning |
| --- | --- | --- |
| `orientation` | `"horizontal"` | `"horizontal"` row or `"vertical"` column |
| `verticalSide` | `"right"` | Side for the column: `"left"` or `"right"` |
| `edgeEnabled` | `true` | Show on mouse over the screen edge |
| `duration` | `1300` | Time it stays open, in ms |
| `cardWidth` | `112` | Preview width |
| `cardGap` | `10` | Gap between previews |
| `panelMargin` | `44` | Distance from the bottom edge (horizontal) |
| `sideMargin` | `12` | Distance from the side edge (vertical) |

## Commands

```sh
omarchy-shell workspace-overview open
omarchy-shell workspace-overview close
omarchy-shell workspace-overview toggle
omarchy-shell workspace-overview state
```

## Remove

```sh
omarchy plugin remove pablopunk.workspace-overview
```

## License

[MIT](LICENSE)
