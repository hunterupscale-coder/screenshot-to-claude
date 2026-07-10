-- Screenshot-to-Claude automation
-- Hotkey: Ctrl+Option+S
--   1. Interactive area screen capture -> clipboard (no file saved)
--   2. Verify the clipboard actually holds an image
--   3. Focus the Claude app, wait 350ms, send Cmd+V to paste
--   4. Show a brief confirmation alert

local CLAUDE_APP = "Claude"
local PASTE_DELAY = 0.35 -- seconds to wait after focusing Claude before pasting

-- Enable the `hs` command-line tool so this can be tested/driven from a terminal.
require("hs.ipc")

-- Simple logger so we can trace what happens on each trigger.
local log = hs.logger.new("shot2claude", "info")

-- Core routine, exposed as a global so it can be invoked via: hs -c "shot2claude()"
function shot2claude()
  log.i("hotkey fired")
  -- Run interactive area select; -c copies to clipboard, no -o file so nothing is saved to disk.
  local task = hs.task.new(
    "/usr/sbin/screencapture",
    function(exitCode, _stdOut, _stdErr)
      -- exitCode 1 typically means the user pressed Esc / cancelled the selection.
      if exitCode ~= 0 then
        hs.alert.show("Screenshot cancelled")
        return
      end

      -- Verify the clipboard actually contains an image.
      local image = hs.pasteboard.readImage()
      if not image then
        hs.alert.show("No image on clipboard")
        return
      end

      -- Focus Claude, then paste after a short delay so the window is ready.
      local claude = hs.application.open(CLAUDE_APP, 5, true)
      if not claude then
        hs.alert.show("Could not find the Claude app")
        return
      end
      claude:activate()

      hs.timer.doAfter(PASTE_DELAY, function()
        hs.eventtap.keyStroke({ "cmd" }, "v", 0)
        hs.alert.show("Pasted screenshot into Claude")
      end)
    end,
    { "-i", "-c" }
  )
  task:start()
end

-- Bind the hotkey to the routine above.
hs.hotkey.bind({ "ctrl", "alt" }, "s", shot2claude)

hs.alert.show("Screenshot-to-Claude loaded (Ctrl+Alt+S)")
