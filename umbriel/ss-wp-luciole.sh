#!/bin/sh
# Luciole and the follow-up folder requests share the scratchpad's private D-Bus.
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
state_home="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CONFIG_HOME="$config_home/umbriel/luciole-scratchpad"
export XDG_STATE_HOME="$state_home/umbriel/luciole-scratchpad"

# Refresh from the normal profile, with Single Window enabled for this instance.
python3 - "$config_home" "$XDG_CONFIG_HOME" "$state_home" "$XDG_STATE_HOME" <<'PY' || exit 1
from pathlib import Path
import re
import shutil
import sys
import tomllib

normal_config, scratchpad_config, normal_state, scratchpad_state = map(Path, sys.argv[1:])
source = normal_config / "luciole"
target = scratchpad_config / "luciole"
settings = (source / "settings.toml").read_text()
browser = re.compile(r"(?ms)^(\[browser\][ \t]*\n)(.*?)(?=^\[|\Z)")

def enable_single_window(match):
    body = re.sub(r"(?m)^single_window[ \t]*=.*\n?", "", match[2])
    return match[1] + "single_window = true\n" + body

settings, count = browser.subn(enable_single_window, settings, count=1)
if not count:
    settings += "\n[browser]\nsingle_window = true\n"
assert tomllib.loads(settings)["browser"]["single_window"] is True

target.mkdir(parents=True, exist_ok=True)
(target / "config.toml").write_bytes((source / "config.toml").read_bytes())
(target / "settings.toml").write_text(settings)

# Luciole also gets fonts, bookmarks, and saved views from the XDG directories.
for source_root, target_root, filenames in (
    (normal_config, scratchpad_config, (
        "gtk-3.0/bookmarks",
        "gtk-3.0/settings.ini",
        "gtk-4.0/settings.ini",
        "dconf/user",
    )),
    (normal_state, scratchpad_state, (
        "luciole/state.toml",
        "luciole/folder_views.toml",
    )),
):
    for filename in filenames:
        source_file = source_root / filename
        if source_file.is_file():
            destination = target_root / filename
            destination.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
            shutil.copy2(source_file, destination)
PY

luciole "$HOME/Pictures/Screenshots" &
luciole_pid=$!
if gdbus wait --session --timeout=5 dev.noctalia.luciole; then
    env -u XDG_ACTIVATION_TOKEN luciole "$HOME/Pictures/PFPs"
    env -u XDG_ACTIVATION_TOKEN luciole "$HOME/Pictures/WALLPAPERS"
fi
wait "$luciole_pid"
