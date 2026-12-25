<h1 align="center">
  <img src="docs/readme/icon.png" alt="No Refunds icon, a tired receipt" width="128" height="128"><br>
  No Refunds
</h1>

<p align="center">
  Your day on your Mac, printed as a shop receipt. All time is non-refundable.
</p>

<p align="center">
  <a href="https://github.com/smokey18/no-refunds/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/release/smokey18/no-refunds.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=6BC7FA" /><img alt="Latest release" src="https://shieldcn.dev/github/release/smokey18/no-refunds.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=0284C7" /></picture></a>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=apple" /><img alt="macOS 14 or later" src="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=apple" /></picture>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/SWIFT-6.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=swift&amp;valueColor=FB923C" /><img alt="Swift 6" src="https://shieldcn.dev/badge/SWIFT-6.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=swift&amp;valueColor=EA580C" /></picture>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=lu:Scale" /><img alt="MIT licence" src="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=lu:Scale" /></picture></a>
</p>

<p align="center">
  <img src="docs/readme/receipt.png" alt="A receipt listing five apps, how often each was opened and for how long, with a total of 6h 25m">
</p>

Built with SwiftUI and AppKit. It never goes online, so your history stays on your Mac.

## Install

On an Apple silicon Mac with macOS 14 or newer, using [Homebrew](https://brew.sh):

```sh
brew install --cask smokey18/tap/no-refunds
```

Then open No Refunds from Spotlight.

The app isn't signed with a paid Apple developer account, so the install clears the block macOS would normally put on it. You can check the code here or build it yourself with `./build.sh`

## Use

Your receipt slides down once a day, at 6 PM unless you change it.

- Press **⌃⇧R** (Control, Shift and R) to see today's receipt at any time, and again to close it.
- Click the tired receipt in your menu bar for past receipts and Settings.
- In Settings, change the shortcut, choose how many apps to list, hide some, or save every receipt to a folder.

<p align="center">
  <img src="docs/readme/receipts.png" alt="Three receipts ending with: Goldfish discount applied, Did you remember to blink, and Please go outside">
</p>

## Licence

[MIT](LICENSE)
