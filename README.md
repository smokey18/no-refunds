<h1 align="center">
  <img src="docs/readme/icon.png" alt="No Refunds icon, a tired receipt" width="128" height="128"><br>
  No Refunds
</h1>

<p align="center">
  A Mac app that turns your day into a shop receipt. All time is non-refundable.
</p>

<p align="center">
  <a href="https://github.com/smokey18/no-refunds/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/release/smokey18/no-refunds.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;v=0.1.2&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=6BC7FA" /><img alt="Latest release" src="https://shieldcn.dev/github/release/smokey18/no-refunds.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;v=0.1.2&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=0284C7" /></picture></a>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=apple" /><img alt="macOS 14 or later" src="https://shieldcn.dev/badge/MACOS-14%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=apple" /></picture>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=lu:Scale" /><img alt="MIT licence" src="https://shieldcn.dev/badge/LICENCE-MIT.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=lu:Scale" /></picture></a>
</p>

<p align="center">
  <img src="docs/readme/demo.gif" alt="A receipt slides down from the Mac menu bar at 6 PM, listing the apps used that day, how often each was opened and the total time">
</p>

Once a day, a receipt slides down your screen with the apps you used, how long you spent in each and how often you switched between them. Your history never leaves your Mac.

## Install

You need a Mac with Apple silicon (M1 or newer), macOS 14 or newer, and [Homebrew](https://brew.sh). Paste this into Terminal:

```sh
brew install --cask smokey18/tap/no-refunds
```

Then open No Refunds from Spotlight. A small receipt appears in your menu bar.

No Refunds isn't signed by Apple yet, so the install also clears the warning macOS would normally show.

To update later, run `brew upgrade no-refunds`

## Use

Your receipt appears at 6 PM, once you've used your Mac for at least 10 minutes that day. To see it sooner, press **⌃⇧R** (Control, Shift and R).

Click the receipt in your menu bar for past receipts and Settings, where you can:

- open No Refunds at login, so it doesn't miss any of your day
- change the time or the shortcut
- list your top 3, 5 or 10 apps, and hide any you'd rather not show
- auto-save every receipt to a folder as an image or PDF
