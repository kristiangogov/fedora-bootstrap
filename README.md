# Fedora Bootstrap

Fedora post-installation setup from code. Add everything you need installed in `group_vars/local.yaml`, 
start the app with `./bin/setup`, interactively select from the menus and Ansible does the rest for you.

Written for Fedora 45 minimal niri and noctalia install, but should work with most spins as well.

## Test in an isolated environment (requires docker)

```bash
docker run -it --rm --name fed-test registry.fedoraproject.org/fedora:latest
# inside the container
sudo dnf install git -y
git clone https://github.com/kristiangogov/fedora-bootstrap.git
cd fedora-bootstrap
./bin/setup   # first run: installs ansible and gum, creates group_vars/local.yaml if not present
# edit group_vars/local.yaml to your desired setup
```

Flatpak apps, services and the `desktop` role may fail in a container.

## Quick start

```bash
git clone https://github.com/kristiangogov/fedora-bootstrap.git
cd fedora-bootstrap
./bin/setup   # first run: installs ansible and gum, creates group_vars/local.yaml if not present
# edit group_vars/local.yaml to your desired setup
```

Move with the arrow keys, select with X, confirm with Enter, then type your sudo password.

**Read `group_vars/local.yaml` before the second run.** The example installs third-party software, and `script_apps` runs remote install scripts as your user.

## Usage

```bash
./bin/setup                        # menu
./bin/setup repos,packages         # selected roles
./bin/setup --all                  # everything
./bin/setup packages -- --check    # dry run (command and shell tasks are skipped)
```

Roles always run in the order listed below. A dry run can fail on a fresh system when a task depends on something not yet installed.

## Roles

| Role | What it does |
|---|---|
| `repos` | RPM Fusion, vendor repos, Flathub. **Removes the Fedora Flatpak remote** by default |
| `update` | Upgrades all packages and reports if a reboot is needed |
| `hostname` | Changes the hostname, if specified in `local.yaml` |
| `packages` | DNF packages and Flatpak apps |
| `installers` | Apps that only ship an install script |
| `media` | Full ffmpeg and codecs. Needs `repos` first |
| `fonts` | Fonts |
| `desktop` | greetd with the Noctalia greeter, the GTK file chooser portal, enables `greetd` and `tailscaled`, boots to the graphical target. Needs `packages` first |

On a fresh install, include `repos` in your first run. GPU drivers are not handled.

The menu is built from `site.yaml`. To add a role, create `roles/<name>/tasks/main.yaml` and add a line for it there.

## Desktop (niri + Noctalia)

The niri, Noctalia, Zed and Starship configs live in a separate dotfiles repo. Apply it after `packages` and before `desktop`:

```bash
./bin/setup repos,packages
# apply your dotfiles
./bin/setup desktop
```

The greeter appearance is synced only when its tmpfiles rule changes. After a theme change, rerun it by hand:

```bash
sudo env GREETER_USER=greetd noctalia-greeter-apply-appearance --setup-system
```

## Configuration

All settings are in `group_vars/local.yaml`.

### Add software

```yaml
packages:
  - htop                            # DNF
  - flatpak:com.obsproject.Studio   # Flathub

script_apps:
  # command name: install command
  uv: curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
```

A `script_apps` entry is skipped if its command already exists. It must not prompt or use `sudo`, and it is never upgraded by this tool. Add `~/.local/bin` and `~/.cargo/bin` to your `PATH` if they aren't there.

## After a run

Added and removed packages, Flatpak apps and binaries are listed and saved to `~/.local/state/setup/last-run.txt`.


## Troubleshooting

- Rerun one role with more output: `./bin/setup media -- -v`
- "RPM Fusion is missing": run `repos`.
- A package isn't found: check the name with `dnf search`, and that `repos` has run.
