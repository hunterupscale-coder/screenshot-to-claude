# Screenshot → Claude

![platform: macOS](https://img.shields.io/badge/platform-macOS-black)
![powered by Hammerspoon](https://img.shields.io/badge/powered%20by-Hammerspoon-orange)
![license: MIT](https://img.shields.io/badge/license-MIT-blue)

Press one hotkey, drag-select any region of your screen, and it lands straight in the
[Claude desktop app](https://claude.ai/download)'s message box — no file saved to disk, no
manual paste. Powered by [Hammerspoon](https://www.hammerspoon.org/).

**Hotkey:** `Ctrl` + `Option` + `S`

![Screenshot-to-Claude demo](docs/demo.gif)

<sub>*Placeholder — a real demo GIF drops in here (see below).*</sub>

<details>
<summary>Recording your own demo GIF</summary>

Drop a recording at `docs/demo.gif` and the image above will render automatically.

1. Record the screen with QuickTime (**File → New Screen Recording**) or `Cmd+Shift+5`,
   capturing a full `Ctrl+Option+S` → drag-select → paste-into-Claude cycle.
2. Convert the `.mov` to a GIF, e.g. with [Gifski](https://gif.ski/) or
   `ffmpeg -i demo.mov -vf "fps=15,scale=900:-1" docs/demo.gif`.
3. `git add docs/demo.gif && git commit -m "Add demo GIF" && git push`.

</details>

## What it does

1. Runs an interactive area screen capture (`screencapture -i -c`) straight to the clipboard — nothing is written to disk.
2. Verifies the clipboard actually holds an image.
3. Focuses the Claude app, waits a beat, and sends `Cmd+V` to paste.
4. Shows a brief on-screen confirmation.

## Quick install

```bash
curl -fsSL https://raw.githubusercontent.com/hunterupscale-coder/screenshot-to-claude/main/install.sh | bash
```

The installer will:

- Install [Homebrew](https://brew.sh/) and Hammerspoon if they're missing.
- **Back up** any existing `~/.hammerspoon/init.lua` to a timestamped file before writing.
- Install this config and (re)start Hammerspoon.

> Prefer not to pipe curl into bash? Clone the repo and run `./install.sh`, or just copy
> [`init.lua`](init.lua) into `~/.hammerspoon/` yourself.

## Grant permissions (required, one-time)

macOS gates screen capture and synthetic keystrokes behind privacy settings. Open
**System Settings → Privacy & Security** and enable **Hammerspoon** under **both**:

| Permission | Why | Note |
|---|---|---|
| **Screen Recording** | Lets `screencapture` see the screen | Takes effect only after you **restart Hammerspoon** |
| **Accessibility** | Lets Hammerspoon send the `Cmd+V` keystroke | Also only picked up on **restart** — quit and reopen Hammerspoon after granting |

> **The #1 gotcha:** macOS grants these permissions, but the *running* Hammerspoon process
> only re-reads them on launch. If the hotkey seems to do nothing, **quit and reopen
> Hammerspoon** after granting.

## Usage

Put your cursor in Claude's message box → press `Ctrl+Option+S` → drag-select a region.
You'll see a "Pasted screenshot into Claude" alert and the image in the input.

## Configuration

Edit the constants at the top of `~/.hammerspoon/init.lua`:

- `CLAUDE_APP` — the target app name (default `"Claude"`).
- `PASTE_DELAY` — seconds to wait after focusing Claude before pasting (default `0.35`).
  Bump this if the paste occasionally lands before the window is ready.

After editing, reload the config: `/opt/homebrew/bin/hs -c "hs.reload()"` (or use the
Hammerspoon menu-bar icon → *Reload Config*).

## Troubleshooting

- **Nothing happens on the hotkey** → 99% of the time it's Accessibility not applied. Run
  `/opt/homebrew/bin/hs -c "print(hs.accessibilityState())"` — if it prints `false`, grant
  Accessibility and **restart Hammerspoon**.
- **Screenshot works but nothing pastes** → same as above (the paste is the part that needs
  Accessibility), or your cursor wasn't in an input field.
- **"Could not find the Claude app"** → make sure the [Claude desktop app](https://claude.ai/download)
  is installed and `CLAUDE_APP` matches its name.

## License

[MIT](LICENSE)
