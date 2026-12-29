# Defyx for the command line

`defyx` runs Defyx VPN on Linux without a desktop: on servers, in scripts and over SSH.
A small daemon holds the connection; every other command talks to it over a local socket.

## Build

```sh
sudo apt install -y cmake g++ libssl-dev nlohmann-json3-dev
cmake -S linux/cli -B build-cli -DCMAKE_BUILD_TYPE=Release
cmake --build build-cli
ctest --test-dir build-cli          # unit tests
sudo cmake --install build-cli      # installs /usr/local/bin/defyx
```

Without `nlohmann-json3-dev` the build downloads nlohmann/json 3.11.3 (checksum pinned).

The daemon also needs the Defyx core, `libdxcore_amd64.so` (x86_64 only). It ships with the
Defyx Linux app in its bundle's `lib/` folder. Copy it to `/usr/local/lib/defyx/`, put it next to
the `defyx` binary, or pass `--core PATH`. The daemon also looks in `/usr/lib/defyx`, `/opt/defyx`
and `/usr/share/defyxvpn/lib`.

## Use

```sh
sudo defyx daemon &          # or the systemd unit below
defyx connect --wait         # exit 0 once connected, 1 if every method failed
defyx status
curl --socks5-hostname 127.0.0.1:5000 https://example.com
defyx disconnect
```

`defyx --help` lists every command. In short:

| Task | Commands |
|------|----------|
| Connection | `status`, `connect [--wait] [--timeout S]`, `disconnect`, `next`, `previous`, `ping` |
| Methods | `methods`, `methods enable/disable NAME…`, `methods move NAME PLACE`, `methods reset`, `methods refresh` |
| Settings | `settings`, `settings set mode proxy\|tun`, `deep-scan`, `reports`, `auto-connect` (`on`/`off`) |
| Defyx Premium | `login [EMAIL]`, `login --code`, `account`, `logout` |

Every command takes `--json` for scripts and `--socket PATH` (or `$DEFYX_SOCKET`).
Exit codes: `0` done, `1` refused or failed, `2` wrong usage, `3` no daemon answers.

### Modes

- **proxy** (default): the core serves SOCKS5 at `127.0.0.1:5000`; point apps at it.
- **tun**: all traffic of the machine goes through Defyx. Needs a root daemon. Over SSH this can
  cut your session, so `defyx settings set mode tun` asks for `--yes` there.

### Defyx Premium

`defyx login you@example.com` asks for the password without echoing it; `defyx login --code`
takes an access code. For scripts, pipe the secret in with `--stdin` instead of putting it on the
command line. Signed in, your plan's methods join the list (`defyx account` shows them). The token
is stored in the daemon's state folder, readable by its owner only, and is never printed.

## Run as a service

```sh
sudo install -m 644 linux/cli/packaging/defyx.service /etc/systemd/system/
sudo systemctl enable --now defyx
defyx settings set auto-connect on    # connect whenever the service starts
```

The system daemon's socket is `/run/defyx/defyx.sock`, owned by root. To use it without `sudo`,
start the daemon with `--group NAME` and add your user to that group.

## Files

| | Root daemon | User daemon |
|---|---|---|
| Settings, account, cached FlowLine | `/var/lib/defyx` | `~/.config/defyx` |
| Core cache | `/var/cache/defyx` | `~/.cache/defyx-cli` |
| Control socket | `/run/defyx/defyx.sock` | `$XDG_RUNTIME_DIR/defyx.sock` |

The daemon logs only its own short lines. What the core prints, including the hosts it connects
to, stays out of the log unless you start the daemon with `--verbose`.
