# Acceptance suite

Black-box tests of KIN through its public interfaces (`interfaces/`). `run.sh` runs every
executable file in `cases/` and prints TAP; a case exits 0 to pass, 77 to skip, anything else to fail.

The suite ships inside each evaluation image, and CI runs the version in this repository against the
latest published image (or hosted sandbox), so a change to a test is checked before it is merged.
