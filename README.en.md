# Kubuntu Unified Update

[![GitHub unique visitors over the last 14 days](.github/badges/visitors.svg)](https://github.com/Paullux/kubuntu-unified-update/graphs/traffic)

One Bash command for APT, Snap, Flatpak and KDE Store updates on Kubuntu with Plasma 6. Sera handles KDE add-ons, including Plasma widgets and some KWin effects.

[Français](README.md)

## Requirements

Bash, `curl`, `jq` and `kpackagetool6`. Installation is per user. Running the alias uses administrator privileges for APT and Snap. The Snap and Flatpak steps run when their respective commands are available.

```bash
sudo apt install curl jq kpackagetool6
```

## Install from a local copy

After extracting the archive or cloning the repository, open a terminal in the project directory.

```bash
bash install.sh
source ~/.bash_aliases
màj
```

Use a different name to keep a preexisting `màj` alias.

```bash
bash install.sh --alias maj-plasma
source ~/.bash_aliases
maj-plasma
```

The installer manages one marked line in `~/.bash_aliases`. Running it again replaces that line, including when you choose a new alias name. Kubuntu normally sources this file from `~/.bashrc`. If you maintain a custom `~/.bashrc`, source `~/.bash_aliases` from it to load the alias in future sessions.

The installer reuses an existing Sera executable. Otherwise, it installs the official GitLab script at `~/.local/bin/sera`. Project scripts go in `~/.local/share/kubuntu-unified-update/`.

## Install from GitHub or Gist

These examples work once the project is published. Substitute the owner, repository and a Git revision. The installer and its companion scripts use the same raw URL base.

```bash
base='https://raw.githubusercontent.com/Paullux/kubuntu-unified-update/COMMIT'
wget -O install.sh "$base/install.sh"
less install.sh
bash install.sh --source "$base"
```

To review all scripts before installation, clone the chosen revision and follow the local installation instructions. To execute the remote installer directly, use the following command.

```bash
( set -o pipefail; wget -qO- "$base/install.sh" | bash -s -- --source "$base" )
```

A Gist can host `install.sh`, `run.sh`, `update-sera` and `uninstall.sh` together. Use a base such as `https://gist.githubusercontent.com/OWNER/ID/raw/REVISION`, or use the Gist to point readers to the repository.

## Use

The alias runs APT, Snap, then Flatpak and its cleanup. It checks Sera itself and then calls `sera -u` once. The updater displays its search and up-to-date status in bold white, its prompt in plain text, success in bold green, and errors in bold red. It asks before replacing a changed GitLab copy and saves the previous file as `~/.local/bin/sera.bak`. A copy of Sera available only on the PATH stays managed by its original installation method.

The package managers can run independently. For example, the installed Sera executable can still check for add-on updates when GitLab is unavailable. The alias returns a failing status if any step failed. Sera may ask before upgrading add-ons or restarting Plasma.

## Uninstall

```bash
bash "$HOME/.local/share/kubuntu-unified-update/uninstall.sh"
```

Open a new terminal afterward. Uninstallation removes the managed alias and project scripts. Sera and its backup remain available in your account.

## License

This independent project is available under the MIT license. Sera is maintained separately by cscs, based on Apdatifier. Its script declares the MIT license using SPDX and is downloaded directly from GitLab. [Sera project](https://gitlab.com/cscs/sera) · [Official installation instructions](https://gitlab.com/cscs/sera/-/blob/main/README.md)
