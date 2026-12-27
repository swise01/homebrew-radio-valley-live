# Radio Valley Live Homebrew tap

Homebrew-managed macOS packaging for [Radio Valley Live](https://github.com/swise01/radio-valley-live-release), the self-hosted home dashboard and wallboard.

**Early macOS distribution, version 1.3.0.** The formula installs the exact release source and nine checksum-pinned pure Python wheels. Homebrew manages Python 3.13. No pip dependency, global pip packages, separate Python installer, automatic startup, or DMG required. The formula is maintained here, not in Homebrew core.

The initial native Apple Silicon (macOS 15) CI passed clean installation, formula tests, runtime smoke tests, restart and uninstall. The independent Intel Mac runtime smoke also passed with existing Homebrew Python. However, Homebrew now treats Intel macOS as [Tier 3](https://docs.brew.sh/Support-Tiers), with no Intel bottles or upstream support; dependency builds can be slow or fail. The formula does not change or overwrite conflicting Python installations. A Homebrew link warning on Intel may be due to another existing Python or OpenSSL installation; resolve the conflict according to the Homebrew documentation rather than blindly forcing an overwrite. The CI workflow prepares only its disposable GitHub-hosted Intel runner to remove known preinstalled conflicting symlinks; it does not do this on users’ Macs. See the [current native Intel and Apple Silicon CI jobs](https://github.com/swise01/homebrew-radio-valley-live/actions/workflows/macos.yml) for exact revision results. Apple Silicon remains the preferred Homebrew platform; Intel is best effort.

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
