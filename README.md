# BC Hunter Rotation Tracker

A lightweight addon for TBC Classic that shows the optimal hunter rotation based on your current haste level. Works for both **Beast Mastery** and **Survival** specs!

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Version](https://img.shields.io/badge/version-1.2.0-green.svg)
![WoW](https://img.shields.io/badge/wow-TBC%20Classic-orange.svg)

## Features

✅ **Automatic Rotation Detection** - Calculates optimal rotation based on effective weapon speed  
✅ **Real-time Haste Tracking** - Monitors all haste sources (Quiver, Serpent's Swiftness, Rapid Fire, Bloodlust, etc.)  
✅ **Color-Coded Display** - Visual feedback as your rotation changes with haste  
✅ **Spec Agnostic** - Works for both Beast Mastery and Survival hunters  
✅ **Talent Detection** - Auto-detects Serpent's Swiftness (BM only)  
✅ **Draggable & Scalable** - Position and size to your preference  
✅ **Lightweight** - Event-driven, minimal CPU usage  
✅ **TBC Prepatch Ready** - Will work in vanilla now, full features in TBC

## Supported Rotations

Based on extensive theorycrafting from the hunter community:

| eWS Range | Rotation | When You'll See It |
|-----------|----------|-------------------|
| ≥ 2.8s | French (5:5:1:1) | Base haste (Quiver only for SV, Quiver + SS for BM) |
| 1.7-2.8s | Long French (5:6:1:1) | With IAotH proc or minor haste buffs |
| 1.5-1.7s | 1:1 | Moderate haste (Rapid Fire, or IAotH + minor buffs) |
| 1.3-1.5s | 1:1 (drift warning) | High haste, may start seeing auto drift |
| 1.15-1.3s | x-1:x (2:3) | Very high haste (RF + BL, or RF + IAotH + buffs) |
| 1.0-1.15s | x-1:x (tighter) | Extreme haste stacking |
| 0.75-1.0s | 1:2 | Near-maximum haste |
| 0.62-0.75s | 1:3 / 2:5 | Theoretical maximum P1 haste |
| < 0.62s | 1:4 | Not achievable in P1 |

## Installation

### Manual Install
1. Download the latest release
2. Extract to `World of Warcraft\_classic_\Interface\AddOns\`
3. Restart WoW or type `/reload`

### From Source
```bash
git clone https://github.com/perryspy/bc-hunter-rotation-tracker.git
cd bc-hunter-rotation-tracker
# Copy HunterRotationTracker folder to your AddOns directory
```

## Usage

### Commands

Type `/hrot` or `/hunterrot` to see available commands:

```
/hrot toggle         - Enable/disable display
/hrot lock           - Lock position
/hrot unlock         - Unlock to drag and reposition
/hrot reset          - Reset position to center
/hrot details        - Toggle detailed rotation info
/hrot scale <0.5-2>  - Set display scale
/hrot ss             - Toggle Serpent's Swiftness (manual override)
/hrot debug          - Show debug info (weapon speed, etc.)
```

### First Time Setup

1. Load into game
2. Type `/hrot unlock`
3. Drag the display where you want it
4. Type `/hrot lock`
5. You're done!

## How It Works

### For Beast Mastery Hunters

**Base haste (3.0 bow):**
- Quiver (15%) + Serpent's Swiftness (20%) = 1.38x multiplier
- 3.0 / 1.38 = **2.17s eWS** → French (5:5:1:1)

**With Rapid Fire:**
- Base × RF (40%) = 1.932x multiplier  
- 3.0 / 1.932 = **1.55s eWS** → 1:1

**With Rapid Fire + Bloodlust:**
- Base × RF × BL (30%) = 2.509x multiplier
- 3.0 / 2.509 = **1.20s eWS** → x-1:x (2:3)

### For Survival Hunters

**Base haste (3.0 bow):**
- Quiver (15%) only = 1.15x multiplier
- 3.0 / 1.15 = **2.61s eWS** → French (5:5:1:1)

**With Rapid Fire:**
- Quiver × RF (40%) = 1.61x multiplier
- 3.0 / 1.61 = **1.86s eWS** → Long French (5:6:1:1)

**With Rapid Fire + Bloodlust:**
- Quiver × RF × BL = 2.093x multiplier
- 3.0 / 2.093 = **1.43s eWS** → 1:1

*SV hunters need more haste to reach the same rotation as BM, but the patterns are identical!*

## Display Information

**Always shown:**
- Current rotation name (color-coded)
- Effective weapon speed (eWS)
- Total haste percentage

**With details enabled:**
- Active haste sources (Quiver, SS, RF, BL, etc.)
- Rotation pattern description
- Transition warnings

**Debug mode:**
- Base weapon speed
- Calculation breakdown

## Haste Sources Tracked

| Source | Haste | Specs | Notes |
|--------|-------|-------|-------|
| Quiver/Ammo Pouch | 15% | All | Passive, always active |
| Serpent's Swiftness | 20% | BM only | Auto-detected from talents |
| Improved Aspect of Hawk | 15% | All | Proc, 12s duration |
| Rapid Fire | 40% | All | 15s duration, 5min CD |
| Bloodlust/Heroism | 30% | All | 40s duration, raid buff |
| Drums of Battle | 5% | All | 30s duration |
| Haste Potion | ~25% | All | 15s duration |
| DST (Dragonspine Trophy) | ~20% | All | Proc, 10s duration |

## Rotation Theory

This addon is based on extensive theorycrafting from:
- [Boukx's Rotation Guide](https://boukx.github.io/rotations/)
- [Diziet's Rotation Tools](https://diziet559.github.io/rotationtools/)
- The Classic & TBC Hunter Discord community

**Core principle:** Match your GCD usage to your Auto Shot timing to maximize DPS while minimizing Auto Shot delays.

### Key Concepts

**Effective Weapon Speed (eWS):** Your actual attack speed after all haste modifiers
```
eWS = Base Weapon Speed / Total Haste Multiplier
```

**French Rotation (5:5:1:1):** Uses Multi-Shot and Arcane Shot's shorter cast times to pack more shots between autos when weapon speed is too slow for pure 1:1

**x-1:x Rotations:** When your GCD and auto shot drift out of sync, periodically let "catchup autos" fire back-to-back before continuing with Steady Shots

## Known Issues

### Current (Vanilla 1.15.8)
- Full Options GUI not available (vanilla API limitations)
- Serpent's Swiftness detection won't work until TBC prepatch
- Use `/hrot ss` to manually toggle SS for now

### After TBC Prepatch
- All features will be fully functional
- Talent detection will work automatically
- Options GUI can be re-enabled

## Roadmap

### Planned Features
- [ ] Weaving recommendations (melee range detection)
- [ ] Audio alerts on rotation changes
- [ ] Shot timer integration (Multi-Shot, Arcane Shot cooldowns)
- [ ] Boss-specific presets
- [ ] Advanced rotation timeline visualization
- [ ] Profile system (save different configs per character)

### Maybe Features
- [ ] DPS estimator
- [ ] Auto-shot clipping detection
- [ ] Integration with swing timer addons
- [ ] Historical haste tracking

## Contributing

Contributions welcome! Please:
1. Fork the repo
2. Create a feature branch
3. Test thoroughly in-game
4. Submit a pull request

## Credits

**Created by:** [perryspy](https://github.com/perryspy)

**Based on theorycrafting by:**
- The Classic & TBC Hunter Discord community
- Boukx, Diziet, Kanja, Chitzen, and many others
- Original French rotation research

## License

MIT License - feel free to use, modify, and distribute!

## Support

- **Issues:** [GitHub Issues](https://github.com/perryspy/bc-hunter-rotation/issues)
- **Discord:** Classic & TBC Hunter Discord
- **Updates:** Watch this repo for TBC prepatch updates!

---

**Good hunting!** 🏹
