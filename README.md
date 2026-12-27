# Radio Valley Live Homebrew tap

Homebrew-managed macOS packaging for [Radio Valley Live](https://github.com/swise01/radio-valley-live-release), the self-hosted home dashboard and wallboard.

**Early macOS distribution, version 1.3.0.** The formula installs the exact release source and nine checksum-pinned pure Python wheels. Homebrew manages Python 3.13. No global pip packages, separate Python installer, automatic startup, or DMG required. The formula is maintained here, not in Homebrew core.

Native Intel Mac runtime smoke testing has passed with an existing Homebrew Python installation. Check the [native Intel and Apple Silicon CI jobs](https://github.com/swise01/homebrew-radio-valley-live/actions/workflows/macos.yml) for clean dependency-resolving installation and testing results before relying on this package. Apple Silicon support is not considered verified until its job passes.

## Install and start

With Homebrew installed:

~~~sh
brew install swise01/radio-valley-live/radio-valley-live
radio-valley-live --loopback
~~~

Choose an Admin password locally at first start. Open the displayed Admin address (default http://127.0.0.1:8781/) and TV wallboard (default http://127.0.0.1:8780/). Guided Setup runs in the browser. Press Ctrl+C in Terminal to stop.

Use the launcher without --loopback to opt in to read-only trusted LAN viewing through the interactive adapter chooser. Never expose either port to the public internet. The Mac formula does not bundle the managed camera relay. Local network permissions and actual Tempest packet reception may differ by macOS version and adapter.

## Upgrade or uninstall

Stop Radio Valley Live before updating:

~~~sh
brew update
brew upgrade swise01/radio-valley-live/radio-valley-live
radio-valley-live --loopback
~~~

Application settings and the local Admin credential are separate from the Cellar under ~/Library/Application Support/Radio Valley Live. Back up this owner-private directory before upgrading. Uninstalling removes the installed program but preserves settings:

~~~sh
brew uninstall swise01/radio-valley-live/radio-valley-live
brew untap swise01/radio-valley-live
~~~

The second command is optional. Retained settings are not removed automatically.

Upstream source: [v1.3.0](https://github.com/swise01/radio-valley-live-release/releases/tag/v1.3.0), AGPL-3.0-only; see LICENSE. The formula and tests contain no household configuration or credentials.
