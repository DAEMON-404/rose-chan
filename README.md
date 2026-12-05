![Rose-chan in Gruvpine Dark](docs/img/board-gruvpine-dark.jpg)
# Rose-chan
Rose-chan is a themed build of 4chan X with a second life as a feature pack. It puts two theme families on the board itself — **Gruvpine** (Dark and Light: warm charcoal, cream, olive and gold with rose, foam and iris accents) and [Rosé Pine](https://rosepinetheme.com/) (Dark and Dawn, upstream palette) — adds the site's own Yotsuba and Yotsuba B as a third pair of palettes, three looks (Dossier Declassified, classic cards, or a flat retro imageboard layout), an optional motion layer, a set of appearance and navigation options, a **Theme** tab in the settings panel, and since October 2026 a command palette, thread search, thread export, pinned posts, repost markers, code block tools, a thread pulse and thumbnail blur. Everything else works the way 4chan X always has.

It is built on [4chan X](https://github.com/ccd0/4chan-x) by ccd0 ([4chan-x.net](https://www.4chan-x.net/)), from version 1.14.24.2. 4chan X is a script that adds various features to anonymous imageboards; it was originally developed for 4chan but has no affiliation with it, and neither does Rose-chan.

- Site and one-click install: https://rose-chan-ff0462.gitlab.io/
- Source code: https://gitlab.com/DAEMON-404/rose-chan
- Install straight from the repo: https://gitlab.com/DAEMON-404/rose-chan/-/raw/master/docs/rose-chan.user.js

## Install
1. Install [Violentmonkey](https://violentmonkey.github.io/) or [Tampermonkey](https://tampermonkey.net/).
2. Install **[the Rose-chan userscript](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js)**. If the Pages site is unreachable, the [raw file](https://gitlab.com/DAEMON-404/rose-chan/-/raw/master/docs/rose-chan.user.js) is the same build.
3. On any board, open `[Settings]` → the new **Theme** tab, and pick a theme.

Two things worth knowing before you install:

- **It replaces 4chan X rather than running beside it.** Rose-chan keeps 4chan X's script name and namespace unchanged on purpose, so your userscript manager installs it over any existing copy and your settings carry over untouched. Two copies of 4chan X running at once conflict, and 4chan X itself warns when it detects them. To go back to stock, reinstall from [4chan-x.net](https://www.4chan-x.net/builds/4chan-X.user.js); it replaces Rose-chan the same way, and your settings survive that trip too.
- **It does not check for updates.** The published file is the no-update build: its `@updateURL` and `@downloadURL` are `https://noupdate.invalid/`, so your manager never fetches anything on its own and cannot quietly swap Rose-chan for something else. To move to a newer build, reinstall from the link above.

The themes are off by default: until you pick one in the **Theme** tab, the board keeps 4chan X's own styling. Three additions are the exception — the motion layer, smooth scrolling and the back-to-top button are **on** from a fresh install and apply whether or not a theme is selected. Untick `Animations`, `Smooth Scrolling` and `Scroll to Top` in the same tab to get stock 4chan X's behaviour exactly. `prefers-reduced-motion` is honoured regardless, unless you override it.

## What it adds
- **Gruvpine Dark and Gruvpine Light**: the user's own blend of Gruvbox warmth and Rosé Pine accents, the same palette as the kitty, Zen and Discord rices. Gold is its accent; greentext is olive. The light variant uses the gruvpine-datasheet page palette, where gold reads as text (4.6:1 on cream).
- **Two Rosé Pine variants**, upstream palette, applied to the board itself — posts, greentext, quotes, files, code blocks, catalog and pagination — not just 4chan X's own dialogs. Dawn deviates in one place: its gold is too pale to read as text, so headings use a deepened gold. [The site](https://rose-chan-ff0462.gitlab.io/#palette) documents it.
- **Yotsuba and Yotsuba B**, the site's own cream and blue, as palettes of their own so the retro look can wear the classic colours with every Rose-chan feature on top.
- **Three looks**: Dossier Declassified (case-file cards, stamps, redaction bars), classic cards, or **retro**, the flat imageboard layout with compact square replies, an unboxed OP and no shadows. One-click presets in the Theme tab set the look, palette, font, spacing and motion together.
- **Follow the system light/dark setting**, plus a header shortcut that flips between the two variants of whichever family you chose (for Yotsuba, between cream and blue).
- **The 4chan.org site pages too**: the front page, FAQ, rules, news, pass, press, legal, contact and feedback pages wear the same theme, with a switcher under the logo since they have no 4chan X header. A pick there follows you to the boards. Existing installs must reinstall once, because the script now also runs on `4chan.org` itself.
- **Vim gallery keys**: in the image gallery `h`/`k` go back, `j`/`l` go forward and `q` closes. On by default, switchable in Images and Videos or the gallery menu; custom keybinds take priority and editable fields are ignored.
- **An animation layer**: new posts fade in, menus and dialogs ease open, thumbnails and catalog cards lift on hover. Three speeds, and `prefers-reduced-motion` is honoured unless you override it.
- **Appearance options**: six accent colours, three density levels, square or rounded corners, a modern font stack, and optional background blur.
- **Navigation extras**: a back-to-top button, a reading progress bar, and smooth scrolling.

### The 2026 feature pack
All of these are on by default and have a switch in Settings; keybinds are in the Keybinds tab.

| Feature | Where | Default key |
|---|---|---|
| **Settings search** | the box at the top of the settings sidebar filters every option across all tabs | |
| **Command palette** | boards (`/g`), watched threads, settings tabs, theme presets, actions, `>>No.` to jump | `Alt+k` or the `>_` header shortcut |
| **Thread search** | bar under the header; text or `/regex/`; non-matching posts fold away; Enter / Shift+Enter walk the hits | `Alt+f` |
| **Export thread** | opening post's menu → Export thread → Markdown, JSON, HTML page | |
| **Pinned posts** | any post's menu → Pin post; the `Pins` header panel lists them across boards and tabs | `Alt+p` |
| **Repost markers** | "repost of >>No." on a file that already appeared in the thread; a counter on the first copy | |
| **Code block tools** | copy button, line count, numbered gutter, palette-matched syntax colours on `[code]` | |
| **Thread pulse** | posts/min over the last 15 minutes and posts left to the bump limit, next to the thread stats | |
| **Blur thumbnails** | every thumbnail blurred until hovered; expanded images, gallery and QR exempt | `Alt+b` or the header menu |

## Browser setup
Rose-chan installs like any other userscript. The notes below cover the managers and browsers 4chan X supports; every install link in them points at the Rose-chan build.

### Firefox
Install [Violentmonkey](https://addons.mozilla.org/en-US/firefox/addon/violentmonkey/), [Tampermonkey](https://addons.mozilla.org/en-US/firefox/addon/tampermonkey/), or [Greasemonkey](https://addons.mozilla.org/en-US/firefox/addon/greasemonkey/) (issues since v4: [#2526](https://github.com/greasemonkey/greasemonkey/issues/2526), [#2576](https://github.com/greasemonkey/greasemonkey/issues/2574)), then **[click here to install Rose-chan](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js)**.

Ports of Greasemonkey are available for [SeaMonkey](https://sourceforge.net/projects/gmport/) and [Pale Moon](https://github.com/janekptacijarabaci/greasemonkey/releases/latest).

### Chromium
Install [Violentmonkey](https://chrome.google.com/webstore/detail/violent-monkey/jinjaccalgkegednnccohejagnlnfdag) or [Tampermonkey](https://tampermonkey.net/), then **[click here to install Rose-chan](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js)**.

### Safari
Install the [Userscripts](https://itunes.apple.com/us/app/userscripts/id1463298887) extension. Enable it by pressing `⌘,`, navigating to the extensions pane and checking the `Userscripts` checkbox. Now open the Userscripts editor by clicking on the `</>` button in the taskbar. Then click on the `+` button and select the `New Javascript` option. Replace the default text with the contents of the Rose-chan **[script](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js)**. Finally save it by pressing `⌘s`.

### WebKitGTK+ / QtWebKit / QtWebEngine
Several minimal browsers have support for userscripts and can run Rose-chan. Due to the lack of the cross-site GM_* API, and lack of support for userscripts in iframes, not all features will work. You may experience crashes when repeatedly solving the default image-based captchas. You can avoid this problem by enabling `Use Recaptcha v1` in your settings.

- **dwb**: Install the userscripts extension, then save the [script](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js) to the `$XDG_CONFIG_HOME/dwb/greasemonkey` or `$HOME/.config/dwb/greasemonkey` directory (creating it if necessary):

  ```
  dwbem -N -i userscripts
  wget -P ${XDG_CONFIG_HOME:-$HOME/.config}/dwb/greasemonkey https://rose-chan-ff0462.gitlab.io/rose-chan.user.js
  ```

- **Midori**: Enable `User addons` in your preferences, under the Extensions tab. In the Privacy tab, check `Enable HTML5 local storage support`. Optionally, if you want Rose-chan to be able to open new tabs when you start or reply to a thread, you will need to check `Allow scripts to open popups` under the Behavior tab. Then click the link to the [script](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js) to install it.

- **Luakit**: Navigate to the [script](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js), then type the command `:usi` to install it.

- **uzbl**: Install the script from https://github.com/singpolyma/singpolyma/blob/master/uzbl/data/scripts/userscript.sh, enable it in your config file, and then save [Rose-chan](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js) to `$XDG_DATA_HOME/uzbl/userscripts` (or `$HOME/.local/share/uzbl/userscripts`). The commands below assume you have run uzbl at least once to create its config file.

  ```
  wget -P "${XDG_DATA_HOME:-$HOME/.local/share}/uzbl/scripts" https://raw.githubusercontent.com/singpolyma/singpolyma/master/uzbl/data/scripts/userscript.sh
  chmod +x "${XDG_DATA_HOME:-$HOME/.local/share}/uzbl/scripts/userscript.sh"
  echo '@on_event LOAD_COMMIT spawn @scripts_dir/userscript.sh document-start' >> "${XDG_CONFIG_HOME:-$HOME/.config}/uzbl/config"
  echo '@on_event LOAD_FINISH spawn @scripts_dir/userscript.sh document-end'   >> "${XDG_CONFIG_HOME:-$HOME/.config}/uzbl/config"
  wget -P "${XDG_DATA_HOME:-$HOME/.local/share}/uzbl/userscripts" https://rose-chan-ff0462.gitlab.io/rose-chan.user.js
  ```

- **qutebrowser**: Save the [script](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js) to the `$XDG_DATA_HOME/qutebrowser/greasemonkey` or `$HOME/.local/share/qutebrowser/greasemonkey` directory:

  ```
  wget -P ${XDG_DATA_HOME:-$HOME/.local/share}/qutebrowser/greasemonkey https://rose-chan-ff0462.gitlab.io/rose-chan.user.js
  ```

### MS Edge
Install [Tampermonkey](https://www.microsoft.com/en-us/store/p/tampermonkey/9nblggh5162s), then **[click here to install Rose-chan](https://rose-chan-ff0462.gitlab.io/rose-chan.user.js)**.

### Other browsers
Rose-chan can be used in some browsers that do not support userscripts using [a local proxy](https://github.com/ccd0/4chan-x-proxy), an upstream tool by ccd0. Not all features will work.

## Please note
**Uninstalling**: Rose-chan disables the native extension, so if you uninstall Rose-chan, you'll need to re-enable it. To do this, click the `[Settings]` link in the top right corner, uncheck "`Disable the native extension`" in the panel that appears, and click the "`Save Settings`" button. If you don't see a "`Save Settings`" button, it may be being hidden by your ad blocker.

**Private browsing**: By default, Rose-chan remembers your last read post in a thread and which posts were made by you, even if you are in private browsing / incognito mode. If you want to turn this off, uncheck the `Remember Last Read Post` and `Remember Your Posts` options in the settings panel. You can clear all 4chan browsing history saved by Rose-chan by resetting your settings.

Use of the "Link Title" feature to fetch titles of Youtube links is subject to Youtube's [Terms of Service](https://www.youtube.com/t/terms) and [Privacy Policy](http://www.google.com/policies/privacy). For more details on what information is sent to Youtube and other sites, and how to turn it off if you don't want the feature, see upstream 4chan X's [privacy documentation](https://github.com/ccd0/4chan-x/wiki/Privacy), which describes this build's behaviour as well.

## Built on 4chan X
Rose-chan is built on [4chan X](https://github.com/ccd0/4chan-x) by ccd0, whose home is [4chan-x.net](https://www.4chan-x.net/). Almost all of the code here is theirs: the features, the settings panel Rose-chan plugs a tab into, the imageboard handling, the build system. Anything Rose-chan does not claim in **What it adds** above is 4chan X's work.

4chan X was previously developed by [aeosynth](https://github.com/aeosynth/4chan-x), [Mayhem](https://github.com/MayhemYDG/4chan-x), [ihavenoface](https://github.com/ihavenoface/4chan-x), [Zixaphir](https://github.com/zixaphir/appchan-x), [Seaweed](https://github.com/seaweedchan/4chan-x), and [Spittie](https://github.com/Spittie/4chan-x), with contributions from many others.

Rose-chan is distributed under the MIT licence, the same terms as 4chan X. [LICENSE](https://gitlab.com/DAEMON-404/rose-chan/-/blob/master/LICENSE) adds a copyright line for Rose-chan's own additions and carries every upstream copyright notice below it, unchanged.

ccd0 and the other 4chan X contributors have no involvement in Rose-chan and do not endorse it. It is an independent project that happens to be built on their work.

Bugs go to whichever project owns them:

- **Reproduces on stock 4chan X** — that is an upstream bug. Follow the steps in upstream's [reporting guide](https://github.com/ccd0/4chan-x/blob/master/CONTRIBUTING.md#reporting-bugs) and report it to the [4chan X issue tracker](https://github.com/ccd0/4chan-x/issues), against stock 4chan X rather than Rose-chan.
- **Only happens with a Rose-chan theme applied, in the Theme tab, or with the motion layer on** — that is ours. Report it to the [Rose-chan issue tracker](https://gitlab.com/DAEMON-404/rose-chan/-/issues).

## Building from source
```
npm install
make
```

The build writes to `testbuilds/`; `testbuilds/4chan-X-noupdate.user.js` is the file published as `docs/rose-chan.user.js`.

## Troubleshooting
First work out which project the bug belongs to. Set the theme back to `None` in the Theme tab and uncheck `Enable animations`, or reinstall stock 4chan X from [4chan-x.net](https://www.4chan-x.net/builds/4chan-X.user.js), and see whether the problem is still there.

- **Still there without Rose-chan's theming**: it is an upstream bug. Try the steps [here](https://github.com/ccd0/4chan-x/blob/master/CONTRIBUTING.md#reporting-bugs), then report it to the [4chan X issue tracker](https://github.com/ccd0/4chan-x/issues?q=is%3Aopen+sort%3Aupdated-desc). If a script update seems to have caused it, older builds are linked from 4chan X's [changelog](https://github.com/ccd0/4chan-x/blob/master/CHANGELOG.md). ccd0 can also be reached in the [4chan X thread on Kissu](https://kissu.moe/maho/res/40); that is a contact for upstream, not for Rose-chan.
- **Only with Rose-chan**: report it to the [Rose-chan issue tracker](https://gitlab.com/DAEMON-404/rose-chan/-/issues). Say which browser and userscript manager you use, which theme was active, and whether the motion layer was on. Back up your settings regularly so a bug cannot take them with it.

## More information
**Rose-chan**

- [Site](https://rose-chan-ff0462.gitlab.io/)
- [Source code](https://gitlab.com/DAEMON-404/rose-chan)
- [Report bugs](https://gitlab.com/DAEMON-404/rose-chan/-/issues)
- [Changelog](https://gitlab.com/DAEMON-404/rose-chan/-/blob/master/CHANGELOG.md)

**4chan X (upstream)**

- [Changelog](https://github.com/ccd0/4chan-x/blob/master/CHANGELOG.md)
- [Frequently Asked Questions](https://github.com/ccd0/4chan-x/wiki/Frequently-Asked-Questions)
- [Privacy](https://github.com/ccd0/4chan-x/wiki/Privacy)
- [Report Bugs](https://github.com/ccd0/4chan-x/issues)
- [Contributing](https://github.com/ccd0/4chan-x/blob/master/CONTRIBUTING.md)
- [Beta channel](https://www.4chan-x.net/builds/4chan-X-beta.user.js) — upstream's testing build. It is stock 4chan X, not a Rose-chan build, and installing it replaces Rose-chan.
- [OneeChan](https://github.com/KevinParnell/OneeChan) — a maintained fork of OneeChan, a style script used in addition to 4chan X.
