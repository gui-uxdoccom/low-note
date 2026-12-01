<p align="center">
  <img src="Assets/icon.png" width="128" height="128" alt="App icon: a speaker with a battery badge">
</p>

# Low Note

A tiny macOS menu bar app that shows your JBL speaker's battery level, with a ⚡ while it is charging, and sends you a note when it gets low. Formerly called JBL Battery.

**Website:** [gui-uxdoccom.github.io/low-note](https://gui-uxdoccom.github.io/low-note/), where you can scroll through a day on battery.

<p align="center">
  <img src="Assets/screenshot-menu.png" width="470" alt="The menu bar shows a speaker icon, a little over half filled, next to 60% and a charging bolt. The open menu reads: JBL Go 4: 60%, charging, Last read 5:51 PM, Refresh Now, Forget This Speaker, Quit Low Note.">
</p>

## Why this exists

I keep a JBL speaker connected to my Mac and use it every day, including for meetings. The problem was that I never knew when it was about to run out of battery. macOS shows nothing for it, and the JBL Portable app only exists for phones, so the first sign of a low battery was the speaker going quiet in the middle of a call.

This app puts the battery level in the menu bar and sends a notification at 10%, so there is time to plug it in before that happens.

<p align="center">
  <img src="Assets/screenshot-notification.png" width="359" alt="Notification: JBL Go 4 battery low. 10% remaining. Plug it in to keep listening.">
</p>

> **Unofficial.** This project is not affiliated with, endorsed by, or supported by JBL or Harman. "JBL" is a trademark of Harman International Industries. The app relies on undocumented behaviour that a firmware update could change.

## Supported speakers

| Model | Status |
|---|---|
| JBL Go 4 | Confirmed (firmware V1.25) |
| Other JBL Portable app speakers (Charge, Flip, Clip, Xtreme…) | Not supported yet. They probably use the same protocol, but each model has to be confirmed on real hardware before it is added. See [Adding a speaker model](#adding-a-speaker-model). |
| JBL headphones and earbuds | Not supported. They use a different message format. |

## Install, step by step

You need a Mac running macOS 12 or later. The whole thing takes about five minutes, most of it waiting for step 1.

There is no ready-made download yet, because distributing a Mac app that opens without security warnings requires a paid Apple Developer account. For now you build the app on your own Mac. You do not need to know how to code; you only paste a few commands.

### 1. Install Apple's command line tools (one time)

Open the **Terminal** app (press ⌘ Space, type "Terminal", press Return) and paste:

```bash
xcode-select --install
```

Click **Install** in the window that appears and wait for it to finish. If it says the tools are already installed, move on.

### 2. Download the code

```bash
git clone https://github.com/gui-uxdoccom/low-note.git
```

```bash
cd low-note
```

### 3. Install the app

```bash
./install.sh
```

This one command builds Low Note, puts it in your **Applications** folder and opens it. After a few seconds it prints `Installed and opened /Applications/Low Note.app`.

The app has no window and no Dock icon. Look for a small speaker icon in the menu bar, at the top right of your screen.

### 4. Answer the two permission questions

- **"Low Note" would like to use Bluetooth:** choose **Allow**. The app cannot read the speaker without it.
- **"Low Note" Notifications:** this one appears as a banner at the top right of the screen. Move the pointer over it, click **Options**, then choose **Allow** if you want the low battery warning. The app works without it. If the banner disappears before you answer, you can turn notifications on later under **System Settings > Notifications > Low Note**.

<p align="center">
  <img src="Assets/screenshot-bluetooth-prompt.png" width="288" alt="macOS dialog: &quot;Low Note&quot; would like to use Bluetooth. Low Note connects to your JBL speaker for about a second at a time to read its battery level. Buttons: Don't Allow, Allow.">
</p>

<p align="center">
  <img src="Assets/screenshot-notification-prompt.png" width="381" alt="macOS banner: &quot;Low Note&quot; Notifications. Notifications may include alerts, sounds, and icon badges. The Options button is open, showing Allow and Don't Allow.">
</p>

### 5. Check that it works

Turn your speaker on and keep it near your Mac. Within about 20 seconds the dash next to the speaker icon turns into a percentage, and the icon fills up to match.

### 6. Start it automatically (optional)

Open **System Settings > General > Login Items** and add Low Note, so it starts whenever you log in.

### Reopening, updating and removing

- **Reopen it after quitting:** press ⌘ Space, type "Low Note" and press Return, or open it from the Applications folder like any other app.
- **Update it:** download the new code (`git pull` inside the `low-note` folder) and run `./install.sh` again. Your permissions are kept.
- **Remove it:** quit Low Note from its menu and drag it from Applications to the Trash.

### If something does not work

| What you see | What to do |
|---|---|
| A dash (`–`) that never becomes a number | Check the speaker is on, nearby, and one of the [supported speakers](#supported-speakers). Close the JBL app on your phone, then choose **Refresh Now**. |
| `!` next to the icon | Bluetooth access was denied. Turn it on under **System Settings > Privacy & Security > Bluetooth**. |
| No low battery banner | Notifications may be off (the menu will say so), or a Focus mode is hiding banners. Alerts still land in Notification Center. |
| The wrong speaker is shown | Choose **Forget This Speaker**, with only your speaker switched on nearby. |

To turn the low battery warning on after the first launch, open **System Settings > Notifications > Low Note** and switch on **Allow notifications**:

<p align="center">
  <img src="Assets/screenshot-notification-settings.png" width="495" alt="System Settings, Low Note notifications page. The Allow notifications switch is on. Desktop, Notification Center and Lock Screen are ticked, and Alert Style is set to Temporary.">
</p>

## Using it

- The menu bar shows a speaker icon and the percentage, for example `60%` or `60%⚡` while charging. The speaker itself is the gauge: it is an empty outline when the battery is flat and fills up solid as it charges.
- A dash (`–`) means the speaker is off, out of range, or has not answered yet.
- Click the icon for details, **Refresh Now**, **Forget This Speaker** and **Quit**.
- The app remembers the first supported speaker it finds, so a neighbour's speaker is ignored. Use **Forget This Speaker** to switch to a different one.
- Readings refresh every three minutes.
- When the speaker falls to 10% and is not charging, you get one notification. It will not repeat until the speaker has been charged.
- Click the notification to open Low Note's menu with a fresh reading.
- If macOS is blocking the app's notifications, the menu shows **Low Battery Alerts Are Off. Open Notification Settings…**, which takes you to the place to turn them on.

## How it works

For each reading the app:

1. Listens for the speaker's Bluetooth LE broadcast to find it.
2. Connects for about a second and sends the same battery request the JBL Portable app uses.
3. Reads the reply (percentage plus a charging flag) and disconnects.

Things worth knowing:

- **It does not touch your audio.** The audio link to your Mac is a separate connection.
- **A second Bluetooth entry may flash** in the macOS Bluetooth menu for a moment during a reading. That is the brief data connection, and it goes away by itself.
- **A reading can be missed** if another device, such as the JBL app on your phone, is connected to the speaker at that moment. The app keeps the last value and tries again on the next cycle.

## Privacy

The app talks only to your speaker over Bluetooth. It has no network access code, collects nothing, and stores one setting on your Mac: the identifier of the speaker it should follow.

## Adding a speaker model

Each model identifies itself with a two-byte product ID in its Bluetooth broadcast. Supported IDs are listed in `knownProducts` in [Sources/BatteryProtocol.swift](Sources/BatteryProtocol.swift).

To add one:

1. Find the product ID with a Bluetooth LE scanner app: look for manufacturer data that starts with `57 00` (Harman); the next two bytes are the product ID.
2. Add it to `knownProducts`, rebuild, and check that the percentage matches the JBL Portable app on your phone, both on battery and while charging.
3. Open a pull request, or an issue with the model name, product ID and what you observed.

## Development

```bash
./test.sh    # unit tests for the protocol parsing
./build.sh   # builds build/Low Note.app
```

- [Sources/BatteryProtocol.swift](Sources/BatteryProtocol.swift): the protocol details (request bytes, reply parsing, supported models). No Bluetooth calls, so it is unit tested.
- [Sources/LowBatteryAlert.swift](Sources/LowBatteryAlert.swift): the rule for when to warn about a low battery. Also unit tested.
- [Sources/MenuBarIcon.swift](Sources/MenuBarIcon.swift): draws the menu bar icon, a speaker that fills with the charge. To check a design change by eye, build and run [Scripts/icon-preview/main.swift](Scripts/icon-preview/main.swift); the command is at the top of that file.
- [Sources/main.swift](Sources/main.swift): the menu bar app, Bluetooth handling and notifications.
- [Tests/main.swift](Tests/main.swift): tests, including frames captured from a real Go 4.

- [docs/index.html](docs/index.html): the project website, a single static page served by GitHub Pages from the `docs` folder.
- [Scripts/make-share-image.swift](Scripts/make-share-image.swift): draws `docs/share.png`, the wide image shown when the website's link is shared.
- [Scripts/make-icon.swift](Scripts/make-icon.swift): draws the app icon. Run `swift Scripts/make-icon.swift` to regenerate `Assets/AppIcon.icns` and `Assets/icon.png` after changing it.

The Bluetooth part itself is not covered by automated tests; it needs a real speaker.

To see the low battery notification without draining a speaker:

```bash
open "build/Low Note.app" --args --test-notification
```

There is no Docker setup, deployment or environment configuration: this is a native macOS app that runs only on the user's Mac and uses no secrets.

The version lives in [VERSION](VERSION) and follows semantic versioning. Changes are recorded in [CHANGELOG.md](CHANGELOG.md).

## Credits

The battery request and reply format were documented by the [hudsonbrendon/jbl-charge5](https://github.com/hudsonbrendon/jbl-charge5) project, which mapped the protocol from the JBL Portable app and verified it on a Charge 5.

## License

[MIT](LICENSE). Anyone may use, copy, change and share this code, including commercially, as long as the copyright notice is kept. It comes with no warranty.
