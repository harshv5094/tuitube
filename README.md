<!-- markdownlint-disable MD040 -->

# tuitube

A small terminal UI for searching YouTube, playing results in mpv, and
downloading them as audio or video with yt-dlp. This bash script is the successor of two scripts in my [dotfiles](https://github.com/harshv5094/dotfiles): `yt-search` and `ext-mp3`.

Search results and saved history are shown in [fzf](https://github.com/junegunn/fzf),
playback uses [mpv](https://mpv.io/), and downloads go through
[yt-dlp](https://github.com/yt-dlp/yt-dlp) + ffmpeg.

## Features

- Fuzzy search YouTube from the terminal (6 results per query)
- Prompts for a search or URL when run without arguments, including with `-d`
- Play videos in mpv, with a picker for the saved history
- Jump into Lofi Girl's live streams with `--lofi`, listed from her streams tab
- Download as MP3 (with thumbnail, metadata and SponsorBlock removal) or MP4
- Optional folder picker for the download destination (`--path`)
- Saves played videos to `~/.tuitube.txt` for later
- Bundled mpv config with YouTube format limits and SponsorBlock
- Optional yt-dlp impersonation (via config/env) for tougher YouTube cases
- On WSL, prefers `mpv.exe` so playback happens natively on Windows

## Dependencies

| Tool     | Needed for                              |
| -------- | --------------------------------------- |
| `fzf`    | All modes                               |
| `yt-dlp` | Search, live streams and downloads      |
| `mpv`    | Playback                                |
| `ffmpeg` | Downloads (conversion)                  |
| `fd`     | Optional, faster folder picker          |
| `curl_cffi` (Python) | Optional, for yt-dlp impersonation (helps play YouTube Music / YouTube audio when requests are blocked) |

Run `make check` to see which required command-line tools are missing. For `curl_cffi`, install it into the same Python environment yt-dlp uses (e.g. `python3 -m pip install curl_cffi`).

## Install

```sh
git clone https://github.com/harshv5094/tuitube.git
cd tuitube
make install
```

This installs the script to `~/.local/bin/tuitube`, copies the bundled
mpv config to `~/.config/mpv`, and installs `config.example` to
`~/.config/tuitube/` (creating `config` if missing). Make sure
`~/.local/bin` is on your `PATH`.

To install only one part:

```sh
make install-script   # just the executable
make install-mpv      # just the mpv config
```

Locations can be overridden:

```sh
make install PREFIX=/usr/local
make install CONFIG_DIR=/etc/xdg
```

## Usage

```sh
tuitube [query|url]                  # search and play, or play a URL directly
tuitube -h|--history [filter]        # pick from saved history
tuitube -l|--lofi [filter]           # list and play Lofi Girl's live streams
tuitube -d|--download [query|url]    # search (or use a URL) and download
tuitube -d --path [query|url]        # choose the download folder with fzf
tuitube -h -d [filter]               # download from history
tuitube --help                       # show help
```

`[filter]` is used as the initial fzf query, so `tuitube -h chill` opens
history already filtered to "chill". A URL skips the search entirely and is
played or downloaded directly. With no query or URL, tuitube asks for one
(including for `tuitube -d`).

When downloading, tuitube asks for the format:

- **Audio (mp3)** — saved to `~/Music/`, with thumbnail, metadata and
  SponsorBlock segments.
- **Video (mp4)** — saved to `~/Videos/`.

Use `-p`/`--path` to choose a different folder with fzf; you can also type a
path in the picker. `--path` requires `--download`.

Played videos are appended to `~/.tuitube.txt` so they show up in
`--history`. `--lofi` is playback only: it lists currently live streams and
does not save to history.

### Config

`make install` copies `config.example` to `~/.config/tuitube/config` (or
`$XDG_CONFIG_HOME/tuitube/config`) if it doesn't exist, and always keeps a
reference copy at `~/.config/tuitube/config.example`. `make uninstall` does
**not** remove the config.

The config is sourced as shell variables:

```sh
# ~/.config/tuitube/config
# yt-dlp impersonation target (requires yt-dlp's curl_cffi backend)
impersonate=chrome
```

Set `impersonate` to a yt-dlp target (e.g. `chrome`, `chrome:windows`,
`firefox`, `safari`) or leave it empty to disable. You can also override at
runtime with `TUITUBE_IMPERSONATE` (`1`/`true` = `chrome`).

Note: `yt-dlp --impersonate` uses the Python `curl_cffi` backend (see
`yt-dlp --list-impersonate-targets`); the standalone `curl-impersonate` binary
is not used by yt-dlp.

### Examples

```sh
tuitube                           # prompt for a search or URL
tuitube lofi hip hop radio        # search and play
tuitube https://youtu.be/...      # play a URL directly
tuitube --history                 # browse everything played before
tuitube --history chill           # filter history with "chill"
tuitube --lofi                    # play a live Lofi Girl stream
tuitube --download <query|url>    # download as mp3 or mp4
tuitube -d --path <query>         # pick where to save the download
tuitube -h -d                     # download from history
```

## Uninstall

```sh
make uninstall        # remove the executable
make uninstall-mpv    # remove the files copied from mpv/
```

## mpv config

The `mpv/` directory is copied to `~/.config/mpv` and contains:

- `mpv.conf` — YouTube format limits and the yt-dlp hook option
- `scripts/sponsorblock.lua` — SponsorBlock integration

## License

Released under the [BSD 3-Clause License](LICENSE).
