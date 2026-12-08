# TODO

Goal: games' rumble plays as the tone that suits my replacement motor (found: Tone 130 Hz, +24 dB, both sides).

1. **Hook game rumble in a real game.** Open a game that rumbles and find a way to catch its rumble: Steam's rumble commands to the controller (USB capture, root backend), the virtual gamepad's force-feedback events, or another layer. Then replay it as the 130 Hz tone with matching strength, and check whether the firmware's own rumble still mixes in.
2. **Optimize once the hook works.** Low latency from game rumble to tone, low CPU use, no stuck vibration, clean start/stop with the plugin.
3. **Kernel driver patch as the final, non-runtime fix.** Patch the Deck's HID driver (`hid-steam`) so rumble is sent as the tuned tone directly, with no background process.
