# Doctor Driving in Assembly

A Dr. Driving-style driving game written in x86 assembly (NASM, 16-bit real mode, VGA mode 13h, 320x200). It has a start menu and two levels: **Highway** (drive 1000 m through traffic before time or fuel runs out) and **Parking** (reverse into the marked bay without hitting the cones).

## How to run

The game is a DOS `.COM` program, so it runs in DOSBox (or any DOS-compatible emulator).

**Option 1: run the ready-made file**

1. Install [DOSBox](https://www.dosbox.com/).
2. Start DOSBox and mount the folder that contains the game:
   ```
   mount c C:\path\to\Doctor-Driving-in-Assembly
   c:
   ```
3. Run it:
   ```
   FILE1.COM
   ```

**Option 2: build from source**

1. Install [NASM](https://www.nasm.us/).
2. Assemble:
   ```
   nasm file1.asm -o file1.com
   ```
3. Run `file1.com` in DOSBox as above.

## Keys

| Key | Action |
|---|---|
| `1` | Menu: start the Highway level |
| `2` | Menu: start the Parking level |
| `Esc` | Menu: quit the game. In a level: go back to the menu |
| `Up Arrow` | Accelerate (switches back to Drive) |
| `Space` | Brake |
| `Left Arrow` | Move one lane to the left |
| `Right Arrow` | Move one lane to the right |
| `Down Arrow` | Reverse (only works when the car is stopped) |
| Any key | Close the end-of-level message and return to the menu |

## Gameplay

- **Highway:** reach 1000 m before the time bar (about 70 seconds) or the fuel bar runs out. Hitting a traffic car costs 50 points.
- **Parking:** reverse into the bay using the parking sensor at the top of the screen. Hitting a cone pushes you back.
- The dashboard shows the speed, gear (D/R), fuel bar, time bar, distance, score, steering wheel and turn indicators.

## Who worked on what

| Phase | Partner A (fatimafayyaz-hash) | Partner B (Nigarish Naseem) |
|---|---|---|
| **Phase 1: screen setup** | Fuel bar, speed box, steering wheel | Road, lane markings, traffic, time / distance / score display |
| **Phase 2: highway driving** | Keyboard controls, acceleration, braking, lane switching | Moving traffic, collisions, fuel and time depletion, score and distance |
| **Phase 3: parking (final)** | Reverse controls, parking sensor, input reset | Start menu, parking scene (cones, bay, success), level reset |

Both partners handled integration and testing.

## Files

- `file1.asm`: full source code
- `FILE1.COM`: assembled game
- `PHASE1.COM`, `PHASE2.COM`: earlier phase builds
