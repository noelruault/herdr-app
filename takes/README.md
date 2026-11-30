# Takes for the quick terminal PR media

These scripts regenerate the GIFs and screenshots on this branch. They drive a debug build of Herdr in a throwaway home under `/tmp/herdr-demo`, and use a private screen-recording toolkit (a helper app with its own Screen Recording and Accessibility grants, plus small `bin/` tools) for captures, key presses and drags.

1. Build Herdr: `cargo build`.
2. Put the pointer on the built-in screen, then set up: `takes/setup.sh target/debug/herdr-app <screen-recording repo>`.
3. Keep your hands off the Mac during the takes: a moved pointer, a key press or a screenshot thumbnail lands in the frame.
4. The drop-down: `<screen-recording>/scripts/run.sh takes/drop.sh`, then `<screen-recording>/scripts/gif.sh /tmp/herdr-demo/drop.mov quick-terminal.gif 1000 66`.
5. The resize: `<screen-recording>/scripts/run.sh takes/resize.sh`, then `<screen-recording>/scripts/gif.sh /tmp/herdr-demo/resize.mov quick-terminal-resize.gif 1000 66`.
6. Settings: `takes/settings.sh`, then copy `/tmp/herdr-demo/settings-*.png` here.

Check four frames of each movie with `scripts/frames.sh` before making a GIF. `66` crops the menu bar strip: the backdrop sits at window level 2, below the drop-down's floating level, so the menu bar shows over it.
