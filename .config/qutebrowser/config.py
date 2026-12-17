import platform
import os
from os.path import expanduser


# helpers
def bind_in_modes(keys, action, modes):
    for mode in modes:
        config.bind(keys, action, mode=mode)


def bind_in_all_modes(keys, action):
    bind_in_modes(keys, action, ("normal", "insert", "passthrough"))


config.load_autoconfig(False)

# general settings
c.url.searchengines = {
    "DEFAULT": "https://search.brave.com/search?q={}",
    "di": "https://dict.cc/?s={}",
    "gs": "https://scholar.google.com/scholar?q={}",
    "doi": "https://doi.org/{}",
    "dev": "https://devdocs.io/#q={}",
    "rs": "https://docs.rs/releases/search?query={}",
    "tldr": "https://chat.openai.com/?temporary-chat=true&q=Give%20a%20TLDR%20for%20{}",
}
c.url.start_pages = ["about:blank"]
c.colors.webpage.preferred_color_scheme = "dark"
c.colors.webpage.bg = "#e5e9f0"
c.tabs.last_close = "startpage"
c.spellcheck.languages = ["de-DE", "en-US"]
c.downloads.position = "bottom"
c.downloads.remove_finished = 1000
with config.pattern("*.prakinf.tu-ilmenau.de/*") as p:
    p.content.notifications.enabled = True

### key bindings
# reload config
config.bind("<Space>x", "config-source")

# make website background white
config.bind("<Space><Space>", "set colors.webpage.bg white")

# don't close tab by accident
config.unbind("d")
config.unbind("D")

# macros are not so useful in a browser, and I hit q by accident too often
config.unbind("q")

# better passthrough and insert mode handling
config.unbind("<Ctrl-v>")
config.bind("I", "mode-enter passthrough")
bind_in_all_modes("<Ctrl-e>", "cmd-set-text -s :open")
bind_in_all_modes("<Ctrl-o>", "cmd-set-text -s :open -t")
bind_in_all_modes("<Ctrl-w>", "tab-close")
config.set("input.mode_override", "passthrough", "*/nextcloud/*")
config.set("input.mode_override", "passthrough", "*.bund.de/*")

# make some custom keybinds work for neo2 with Karabiner
config.bind("<Alt-d>", "cmd-set-text :")
config.bind("<Alt-i>", "cmd-set-text /")
config.bind("<Alt-s>", "cmd-set-text ?")
config.bind("<Alt-b>", "zoom-in")
config.bind("<Alt-t>", "zoom-out")
config.bind("<Alt-c><Alt-c>", "navigate next")
config.bind("<Alt-l><Alt-l>", "navigate prev")

# history
bind_in_all_modes("<Ctrl-t>", "back")
bind_in_all_modes("<Ctrl-i>", "forward")

# better scrolling in all modes
bind_in_all_modes("<Ctrl-u>", "scroll-page 0 -0.5")
bind_in_all_modes("<Ctrl-d>", "scroll-page 0 0.5")

# tabs
config.bind("gl", "tab-focus last")
config.bind("<Space><Tab>", "tab-focus last")
config.bind("<Return><Tab>", "tab-focus last")
config.bind("gt", "tab-next")
config.bind("gT", "tab-prev")
for i in range(1, 10):
    config.bind(f"g{i}", f"tab-focus {i}")
    bind_in_all_modes(f"<Ctrl-{i}>", f"tab-focus {i}")

# search primary selected text
config.bind("sd", "open -t di {primary}")
config.bind("ss", "open -t gs {primary}")

# yank primary selected text to clipboard
config.bind("ys", "yank selection")

# go watch
config.bind("gw", "spawn mpv {url}")
### end of key bindings

# set PATH on macos
system = platform.system()
if system == "Darwin":
    home_dir = expanduser("~")
    path = os.environ["PATH"]
    path += os.pathsep + home_dir + "/.local/bin"
    path += os.pathsep + "/opt/homebrew/bin"
    os.environ["PATH"] = path
