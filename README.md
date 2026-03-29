# MaHarmonium

A standalone harmonium instrument for macOS. Uses the MacBook lid angle sensor as bellows — tilt the screen gently to control airflow, or hold Space to pump.

Built with Swift + SwiftUI, AVAudioEngine, and [pybooklid](https://github.com/bruiselea/pybooklid) for lid sensor access. Inspired by [MAcordion](https://github.com/bruiselea/MAcordion).

---

## Requirements

- macOS 13+
- Python 3 (for lid sensor — optional)

## Setup

```bash
./setup.sh   # creates .venv and installs pybooklid
swift run MaHarmonium
```

> **First launch:** macOS will likely block the app since it runs without App Sandbox (needed for the lid sensor). Go to **System Settings → Privacy & Security** and click **Allow Anyway**.

---

## Playing

### Bellows

| Mode | How |
|------|-----|
| Lid sensor | Tilt the screen within **70°–130°** — velocity of movement drives airflow |
| Keyboard | Hold **Space** to pump |

No airflow = silence, even if keys are held. This is intentional — it's how a real harmonium works.

### Keys

**White keys**

| Key | A | S | D | F | G | H | J | K | L | ; |
|-----|---|---|---|---|---|---|---|---|---|---|
| Note | C | D | E | F | G | A | B | C | D | E |

**Black keys**

| Key | W | E | T | Y | U | O | P |
|-----|---|---|---|---|---|---|---|
| Note | C# | D# | F# | G# | A# | C# | D# |

### Controls

| Key | Action |
|-----|--------|
| `Z` / `X` | Octave down / up |
| `Tab` | Toggle drone (Sa = C, sustained) |
| `Space` | Bellows pump (keyboard mode) |
| `` ` `` | Toggle debug overlay |

---

## How it works

**Lid sensor** — The app spawns a Python subprocess (`python3 -c "from pybooklid import read_lid_angle; ..."`) at 5Hz to read the hinge angle. Airflow is computed from the *velocity* of angle change, not the raw angle. Active range is 70°–130° so the screen barely needs to move.

**Bellows physics** — A simple air pressure model: movement fills the tank, active notes drain it, leaks cause natural decay. Pressure drives MIDI CC11 (expression) and a low-pass filter sweep (muffled → bright).

**Sound** — `AVAudioUnitSampler` with General MIDI program 20 (Reed Organ) from the system DLS soundfont, routed through a single-band EQ for the filter effect.

---

## Architecture

```
MaHarmonium/
├── MaHarmoniumApp.swift        App entry, key event capture
├── Audio/
│   └── AudioEngine.swift       AVAudioEngine + DLS sampler + EQ
├── Input/
│   └── NoteMapper.swift        Keycode → MIDI note mapping
├── Models/
│   └── BellowsModel.swift      Air pressure physics
├── Sensors/
│   ├── HingeMonitor.swift      Python subprocess bridge to pybooklid
│   └── VelocityCalculator.swift  Angular velocity → normalized airflow
├── ViewModels/
│   └── HarmoniumViewModel.swift  30Hz coordinator
├── Views/
│   └── ContentView.swift       SwiftUI UI
└── Resources/
    └── lid_angle_stream.py     Streaming angle reader (future use)
```

---

## Notes

- The app disables App Sandbox (`com.apple.security.app-sandbox = false`) to allow Python subprocess spawning. It cannot be distributed via the Mac App Store.
- If `pybooklid` is not installed, the app falls back to spacebar mode automatically — no configuration needed.
- Lid sensor range is intentionally narrow (70°–130°). Small, controlled movements give the most expressive playing.
