# CombatStats - WoW 1.12 Addon

A World of Warcraft addon for the 1.12 client that displays combat statistics in a movable window.
Turtle WoW compatible.

![Sample1](./CombatStats/combatstats1.PNG)
![Sample2](./CombatStats/combatstats2.PNG)
## Features

- **Movable Window**: Drag the title bar to position the window anywhere on screen
- **Combat Tracking**: Automatically tracks when you enter/exit combat
- **Statistics Display**:
  - Number of misses
  - Number of hits
  - Number of critical hits
  - Number of extra attacks gained
  - Number of dodges (performed by target)
  - Number of parries (performed by target)
  - Number of blocks (performed by target)
  - Total attacks
  - Miss percentage
- **Position Memory**: Window position is saved between sessions

## Installation

1. Navigate to your World of Warcraft installation folder
2. Go to the `Interface\AddOns` directory
3. Copy the `CombatStats` folder into the `AddOns` directory
4. Launch World of Warcraft and enable the addon in the character selection screen

## Usage

- The addon automatically starts tracking combat when you enter combat
- Statistics reset each time you enter a new combat
- Drag the window by the title bar to reposition it
- Window position is automatically saved
- Show/hide the window with:
  - `/combatstats show`
  - `/combatstats hide`
  - `/combatstats` (toggle)

## Files

- `CombatStats.toc` - Addon configuration file
- `CombatStats.lua` - Main addon logic and event handling
- `CombatStats.xml` - User interface definition

## Compatibility

- **Interface Version**: 11200 (WoW 1.12)
- **Tested on**: WoW 1.12 client

## Notes

This addon was designed for the vanilla WoW 1.12 client and uses the combat log events available in that version. The statistics reset automatically when entering new combat encounters.
