# Xonsh configuration — mirrors Configs/Fish/Fish.home.nix (starship prompt,
# aliases, zoxide, nix wrappers) so xonsh behaves like fish. Fish remains the
# login shell; this is opt-in (start xonsh by hand or `chsh -s $(which xonsh)`).

import os

from xonsh.dirstack import cd as _cd

# Starship prompt; the config is ~/.config/starship.toml (Configs/Starship).
execx($(starship init xonsh --print-full-init))

# zoxide (z / zi), replacing cd memory.
execx($(zoxide init xonsh), "exec", __xonsh__.ctx, filename="zoxide")

# nix-shell / nix run|develop wrappers (same role as fish's promptInit).
execx($(any-nix-shell xonsh))

# Aliases — kept in sync with Configs/Fish/Fish.home.nix.
aliases["trash"] = "gio trash"
aliases["ll"] = "eza -a -l --icons auto"
aliases["ls"] = "eza --icons auto -a"
aliases["icat"] = "kitten icat"
aliases[":q"] = "exit"  # yes i accidently type :q intead of exit on terminal
aliases["shelp"] = "nix-shell -p"
aliases["c"] = "clear"
aliases["lg"] = "lazygit"
aliases["nv"] = "nvim"
aliases["th"] = "touch"
aliases["py"] = "python"
aliases["make"] = ["make", "-j", str(os.cpu_count() or 1)]


def take(*dirs):
    """mkdir -pv $args and cd into the first one (fish `take`)."""
    for d in dirs:
        os.makedirs(d, exist_ok=True)
    if dirs:
        _cd([dirs[0]])


aliases["take"] = take
