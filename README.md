# Fedora Bootstrap

Fedora post-installation setup from code. Pick what you want from a menu and Ansible does the rest.

Written for Fedora 45 KDE, but should work with most other spins as well.

<img src="https://i.imgur.com/27W3BAw.png" alt=""/>

## Test in isolated environment (requires docker)

```bash
docker run -it --rm --name fed-test registry.fedoraproject.org/fedora:latest
# inside the container
sudo dnf install git -y
git clone https://github.com/kristiangogov/fedora-bootstrap.git
cd fedora-bootstrap
./bootstrap.sh
./bin/setup # system (firmware) can't be ran for obvious reasons ;)
eval "$(starship init bash)"
```

## Quick start

```bash
git clone https://github.com/kristiangogov/fedora-bootstrap.git
cd fedora-bootstrap
./bootstrap.sh    # installs ansible, gum, git and Ansible collections
cp group_vars/local.example.yaml group_vars/local.yaml # optional
./bin/setup
```

Move with the arrow keys, select with Space, confirm with Enter, then type your sudo password.

**Read `group_vars/` before running.** The example installs third-party software, and `script_apps` runs remote install scripts as your user.

## Usage

```bash
./bin/setup                      # menu
./bin/setup repos,apps           # selected roles
./bin/setup --all                # everything
./bin/setup apps -- --check      # dry run (command and shell tasks are skipped)
```

Roles always run in the order listed below. A dry run can fail on a fresh system when a task depends on something not yet installed.

## Roles

| Role | What it does |
|---|---|
| `repos` | RPM Fusion, vendor repos, Flathub. **Removes the Fedora Flatpak remote** by default |
| `update` | Upgrades all packages and reports if a reboot is needed |
| `system` | Hostname, firmware check, snapper, enable and disable services |
| `essentials` | Base command-line packages |
| `media` | Full ffmpeg and codecs. Needs `repos` first |
| `apps` | DNF and Flatpak apps |
| `installers` | Apps that only ship an install script |
| `fonts` | Fonts |

On a fresh install, include `repos` in your first run. GPU drivers are not handled.

## Configuration

- `group_vars/all.yaml`: public defaults.
- `group_vars/local.yaml`: your overrides.

A key in `local.yaml` replaces the whole value from `all.yaml`; lists are not merged.

### Add software

```yaml
apps_dnf_packages:
  - htop

apps_flatpaks:
  - com.obsproject.Studio

script_apps:
  # command name: install command
  uv: curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
```

A `script_apps` entry is skipped if its command already exists. It must not prompt or use `sudo`, and it is never upgraded by this tool. Add `~/.local/bin` and `~/.cargo/bin` to your `PATH` if they aren't there.

## After a run

Added and removed packages, Flatpak apps and binaries are listed and saved to `~/.local/state/setup/last-run.txt`.

Snapper needs a config before its timers do anything:

```bash
sudo snapper -c root create-config /
```

## Troubleshooting

- Rerun one role with more output: `./bin/setup media -- -v`
- "RPM Fusion is missing": run `repos`.
- A package isn't found: check the name with `dnf search`, and that `repos` has run.