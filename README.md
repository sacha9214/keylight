# KeyLight

One button in your Mac's Control Center that turns the keyboard backlight on or off, the way the Dark Mode button works.

![The same keyboard with KeyLight off and on](docs/keylight.png)

macOS has a brightness slider for the keyboard, but no on/off button. In automatic mode, it also keeps changing the light by itself. KeyLight adds the missing button:

- **On**: the light stays on. The first time it starts at 60%, then it goes back to the last level you used.
- **Off**: the light stays off, even in the dark.
- **Nothing runs in the background.** macOS keeps the setting by itself.

It works alongside Apple's own Keyboard Brightness slider.

## Install

You need a Mac with Apple silicon, a backlit keyboard, macOS 26 or later, and Apple's Command Line Tools (`xcode-select --install`). You don't need Xcode.

```bash
git clone https://github.com/sacha9214/keylight.git
cd keylight
./build.sh --install
open ~/Applications/KeyLight.app
```

Then open Control Center, click **Edit Controls**, search for **KeyLight** and add **Keyboard Light**.

If it isn't in the list, right-click the desktop, choose **Edit Widgets**, close it, and look again.

To give control back to macOS, open KeyLight and choose **Automatic**.

## Good to know

- KeyLight uses a private part of macOS, because Apple has no public API for the keyboard light. A macOS update could break it.
- It has been tested on one Mac so far: a MacBook Air M3 with macOS 27.0. If you try it on another one, please open an issue and say how it went.
- If you change the light with the keyboard keys or Apple's slider, the button can keep showing the old state. Press it once more if that happens.

## How it works

- [`Shared/KeyboardLight.swift`](Shared/KeyboardLight.swift) talks to `KeyboardBrightnessClient` in the private CoreBrightness framework.
- [`Controls/Controls.swift`](Controls/Controls.swift) is the Control Center button, a WidgetKit `ControlWidget`. It runs in the sandbox, with one exception that lets it reach `com.apple.backlightd`.
- [`metadata.py`](metadata.py) replaces a step that normally needs Xcode. Control Center ignores a button without App Intents metadata, and the tool that generates it only ships with Xcode. This script writes the file from the compiled binary.

That last part may help you if you want to build your own Control Center button without installing Xcode.

## Uninstall

Open KeyLight and choose **Automatic**, remove the button from Control Center, then delete `~/Applications/KeyLight.app`.

## License

[MIT](LICENSE)
