# Welcome MOTD Box

<img src="src/thumbnail.png" width="96" alt="Welcome MOTD Box">

![Factorio](https://img.shields.io/badge/Factorio-2.1-EF8E24?style=flat-square&logo=factorio&logoColor=white)
![Lua](https://img.shields.io/badge/Lua-5.2-2C2D72?style=flat-square&logo=lua)
![Space Age](https://img.shields.io/badge/Space_Age-Compatible-0A84FF?style=flat-square)
![Multiplayer](https://img.shields.io/badge/Multiplayer-Supported-2EA44F?style=flat-square)

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/spreed)

A small **Factorio** mod that shows players a **message of the day** when they join your server.

Welcome new players, share the server rules or let everyone know why there's a train parked in the middle of the main bus.

**Press `Alt + I` or click the toolbar button to read the message again.**

## Features

- Greets each player by name
- Supports [Factorio rich text](https://wiki.factorio.com/Rich_text) for colors, fonts and item icons
- Lets you set two optional headings, hide the greeting or show the large logo
- Fits the window to each player's display and scrolls longer messages
- Updates open windows when you edit the message
- Lets admins require the MOTD on join or leave it up to each player
- Includes English and German translations and a help page for Informatron

## Usage

Install **Welcome MOTD Box** from the [Factorio Mod Portal](https://mods.factorio.com/mod/welcomemotdbox) or copy the matching release ZIP into your Factorio mods folder. Version 2.1.0 works with Factorio 2.1 both with and without Space Age.

Open **Settings → Mod settings → Map** and enter your message in **Content**. Leave both headings blank to hide the header.

|Setting|What it does|
|---|---|
|Always show the MOTD on join|Shows the message to everyone on join. Enabled by default.|
|Show the MOTD on join|Lets each player opt out under **Per player** when the server allows it.|
|Window width and height|Defaults to 940 × 480 with a minimum of 240 for each setting.|
|Show greeting|Adds the player's name above the message.|
|Show logo in content|Displays the large logo above the greeting.|

Drag the title bar to move the window. Close it with **×**, `Esc`, the inventory key or the same shortcut you used to open it.

## Screenshots

![Welcome message with headings, a personal greeting, server rules and science packs](screenshots/big_1.png)

|Compact window|Scrolled to the rules|
|---|---|
|![Beginning of the message](screenshots/small_1.png)|![Rules and science pack icons](screenshots/small_2.png)|

![Map settings for Welcome MOTD Box](screenshots/global_settings.png)

### Rich text example

Paste this line into **Content** to recreate the message in the screenshots. Use `\n` for a new line and `\t` for three spaces.

```text
This is just another Factorio Server\nPlaying Vanilla, no mods, just [font=default-bold]Fun[/font]![fluid=crude-oil]\n\n[color=orange][font=default-bold]\tRules[/font][/color]\n\t- No flaming\n\t- No laming\n\t- No Griefing\n\n\t\t\t[item=automation-science-pack][item=logistic-science-pack][item=chemical-science-pack][item=military-science-pack][item=production-science-pack][item=utility-science-pack][item=space-science-pack]
```

## Development

Run these commands from the repository root in PowerShell. Adjust the executable path to match your installation.

```powershell
.\packAndDeployToFactorioPath.ps1 -PackageOnly
.\tests\Run-Tests.ps1 -FactorioPath 'H:\SteamLibrary\steamapps\common\Factorio\bin\x64\factorio.exe'
```

The tests use Factorio 2.1.24 or newer and isolated temporary directories. They create and reload maps, compare simulation checksums and exercise the GUI in vanilla and Space Age. Use `-VanillaOnly` if you don't have the expansion. A separate temporary copy simulates clicks, shortcuts and reconnects.

Run `.\packAndDeployToFactorioPath.ps1` to build the ZIP in `dist` and install it in `%APPDATA%\Factorio\mods`. The script verifies the contents before replacing a ZIP of the same version. Older versions stay in place.

## Contributing

Issues and pull requests are welcome!

Initially created by **Markus Karl Wackermann**.

[!["Buy Me A Coffee"](https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png)](https://buymeacoffee.com/spreed)
