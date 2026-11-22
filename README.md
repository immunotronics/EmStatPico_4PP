# EmStat Pico 4PP

A Windows-only Flutter application shell for the EmStat Pico 4PP instrument, with an
ImmunoTronics visual identity and a simplified workspace navigation.

## Interface

- `Overview` presents device status and shortcuts to the main work areas.
- `Measurement` groups the 4PP and van der Pauw screens under one area.
- `History` lists completed measurements, auto-saves them locally, and exports one or all records as JSON.
- `Switches` and `Terminal` remain available as separate work areas.
- The layout adapts to narrower windows by collapsing the side navigation.

## Project structure

- `lib/app/` composes the application, navigation, theme, and shared UI elements.
- `lib/core/` contains the shared `UsbPort` and `EmStatDevice` classes.
- `lib/features/<feature>/` contains each feature's view and ViewModel.
- `assets/brand/` contains the ImmunoTronics logo.

## Device functionality

The repository currently provides UI scaffolding. USB communication, device
control, measurement execution, and terminal commands are not implemented.
The measurement-related core classes and ViewModels are kept separate from the
UI so they can be implemented later without coupling them to the presentation
layer.

The history view model accepts completed records through
`addCompletedMeasurement`. When the measurement runner is implemented, it must
send each finished 4PP or van der Pauw record to this method for auto-save and
history display. Auto-saved history is stored in the current user's
`%APPDATA%\ImmunoTronics\EmStat Pico 4PP\measurement_history.json` file.
Manual exports are written to `Documents\EmStat Pico 4PP\Exports`.

The project currently targets Windows and does not include Android platform
configuration.

## Authors

- Jarosław Judek — <jjudek@immunotronics.net>
- Marcin Szymon Filipiak — <msfilipiak@immunotronics.net>

## License

This is open source software licensed under the BSD 3-Clause License. See
[LICENSE](LICENSE) for the license terms.
