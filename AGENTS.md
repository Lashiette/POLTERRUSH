# Workspace Rules — POLTERRUSH

## Mute Audio on Every Agent Game Launch (Mandatory)
- **ALWAYS pass `--audio-driver Dummy`** whenever launching `godot_console.exe` or `godot` (for live GPU screenshot captures, simulations, verification scripts, `--import`, or tests).
- Never launch the game with the system audio driver enabled when triggered by the agent, so game music and SFX never play unexpectedly through the user's speakers.
- In automated capture/test scripts, additionally set `AudioFX` music and SFX volumes to `0.0` (and `AudioServer.set_bus_mute(0, true)`) as a second safeguard.
