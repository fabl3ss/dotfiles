# Pi Voice in all focused inputs

This global extension loads the managed Pi Voice package through a small adapter.
The package remains installed and updateable, but its extension resource is
disabled in `~/.pi/agent/settings.json` to avoid loading it twice.

- The configured voice shortcut (currently Ctrl+Alt+V) is intercepted before focus routing.
- Dictation is delivered as bracketed paste to the component focused when capture is invoked.
- Select a free-text field first: Other in questions, or Tab to the quiz note.
- Space to finish and Escape to discard remain owned by Pi Voice.
- If focus changes before insertion, text is kept in the main editor with a warning.
- No transcript is submitted automatically.

Run `/reload` after installation. Real microphone behavior must be checked in the TUI.

Tests: `node --test ~/.pi/agent/extensions/voice-everywhere/bridge.test.mjs`

Rollback: remove this directory and change the Pi Voice package entry in settings
back to `"npm:@earendil-works/pi-voice"`, then `/reload`. The pre-change settings
snapshot is `settings.before.json`; do not overwrite newer unrelated settings with it.
