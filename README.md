<div align="center">

<img src="docs/readme/icon.png" alt="No Refunds icon, a tired receipt" width="128">

# No Refunds

Your day on your Mac, printed as a shop receipt. All time is non-refundable.

[![Latest release](https://img.shields.io/github/v/release/smokey18/no-refunds?color=6BC7FA)](https://github.com/smokey18/no-refunds/releases/latest)
![macOS 14 or later](https://img.shields.io/badge/macOS-14%2B-6BC7FA)
[![MIT licence](https://img.shields.io/badge/licence-MIT-6BC7FA)](LICENSE)

<img src="docs/readme/receipt.png" alt="A receipt listing five apps, how often each was opened and for how long, with a total of 6h 25m" width="75%">

</div>

## Install

You need a Mac with Apple silicon (M1 or newer) and macOS 14 or later.

Open the **Terminal** app, paste this line and press Return:

```sh
curl -fsSL https://raw.githubusercontent.com/smokey18/no-refunds/main/install.sh | sh
```

This puts No Refunds in your Applications folder and opens it. Run the same line again to update.

<details>
<summary>Install without Terminal</summary>

1. Download `No-Refunds.zip` from the [latest release](https://github.com/smokey18/no-refunds/releases/latest) and open it.
2. Drag No Refunds into Applications and open it.
3. macOS blocks it the first time, because it isn't signed with a paid Apple developer account. Go to **System Settings**, then **Privacy & Security**, and click **Open Anyway**.

</details>

## What you get

- Your top five apps, how often you opened them and for how long
- App switches, longest focus, screen time and battery used
- A closing remark on how your day went

<p align="center">
  <img src="docs/readme/receipts.png" alt="Three receipts ending with: Goldfish discount applied, Did you remember to blink, and Please go outside" width="90%">
</p>

## Use

Your receipt slides down once a day, at 6 PM unless you change it. No Refunds lives in your menu bar and stays out of the Dock.

- Press **⌃⌥⌘R** (Control, Option, Command and R) to see today's receipt at any time. Press it again to close it.
- Click the tired receipt in the menu bar for past receipts and Settings.
- Click **Copy image** on a receipt to share it.
- In Settings, save every receipt to a folder or keep certain apps off it.

<p align="center">
  <img src="docs/readme/settings.png" alt="The Settings window" width="75%">
</p>

## Questions

**Does it send my data anywhere?**
No. The app never goes online. It records app names and times, not what you do inside them, and keeps them on your Mac in `~/Library/Application Support/NoRefunds`.

**Why didn't I get a receipt?**
You need at least 10 minutes of use. If you were away at receipt time, it appears when you're back.

**Why is last night on yesterday's receipt?**
A day runs from 4 AM to 4 AM, so late nights count towards the day before.

**How do I remove it?**
Turn off **Open at login** in Settings, quit the app and move it from Applications to the Bin. To delete your history too, remove the folder above.

## Development

You need Xcode 26 or later. There are no outside packages.

```sh
git clone https://github.com/smokey18/no-refunds.git
cd no-refunds
./build.sh    # build the app into the build folder
swift test    # run the tests
```

## Licence

[MIT](LICENSE)
