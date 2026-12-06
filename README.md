<!-- markdownlint-disable MD040 -->

# tuitube

A small terminal UI for searching YouTube, playing results in mpv, and
downloading them as audio or video with yt-dlp. This bash script is the successor of two scripts in my [dotfiles](https://github.com/harshv5094/dotfiles): `yt-search` and `ext-mp3`.

Search results and saved history are shown in [fzf](https://github.com/junegunn/fzf),
playback uses [mpv](https://mpv.io/), and downloads go through
[yt-dlp](https://github.com/yt-dlp/yt-dlp) + ffmpeg.

## Features

- Fuzzy search YouTube from the terminal (6 results per query)
- Play videos in mpv, with a picker for the saved history
- Jump into Lofi Girl's live streams with `--lofi`, listed from her streams tab
- Download as MP3 (with thumbnail, metadata and SponsorBlock removal) or MP4
- Optional folder picker for the download destination (`--path`)
- Saves played videos to `~/.tuitube.txt` for later
- Bundled mpv config with YouTube format limits and SponsorBlock
- On WSL, prefers `mpv.exe` so playback happens natively on Windows

## Dependencies

| Tool     | Needed for                              |
| -------- | --------------------------------------- |
| `fzf`    | All modes                               |
| `yt-dlp` | Search, live streams and downloads      |
| `mpv`    | Playback                                |
| `ffmpeg` | Downloads (conversion)                  |
| `fd`     | Optional, faster folder picker          |

Run `make check` to see which ones are missing.

## Install

```sh
git clone https://github.com/harshv5094/tuitube.git
cd tuitube
make install
```

This installs the script to `~/.local/bin/tuitube` and copies the bundled
mpv config to `~/.config/mpv`. Make sure `~/.local/bin` is on your `PATH`.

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

```
tuitube <query>                      # search and play
tuitube <url>                        # play a URL directly (no search)
tuitube -h|--history [filter]        # pick from saved history
tuitube -l|--lofi                    # list Lofi Girl's live streams
tuitube -d|--download <query|url>    # search (or use a URL) and download
tuitube -d --path <query>            # choose the download folder with fzf
tuitube -h -d [filter]               # download from history
tuitube --help                       # show help
```

Downloads default to `~/Music` for audio and `~/Videos` for video.
Played search results are appended to `~/.tuitube.txt`.
`--lofi` is playback only: it lists Lofi Girl's live streams and does not save to history.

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
