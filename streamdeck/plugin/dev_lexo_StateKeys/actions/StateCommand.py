"""
State Command action: run a command on key press, show an icon picked by a
status command.

Settings (in the page JSON, the two commands can also be edited in the GUI):
  command         run on key press, e.g. ".../streamdeck-mic-mute.sh"
  status_command  run once a second; its first word is the state, e.g. "muted"
  icons           {state: icon path}; "default" is used for unknown states
  icon_size       icon scale on the key (0..1, optional)
"""

import os
import subprocess
import threading

import gi
gi.require_version("Adw", "1")
from gi.repository import Adw

from loguru import logger as log

from src.backend.PluginManager.ActionBase import ActionBase

# Inside the Flatpak sandbox commands must run on the host (wpctl, the repo scripts)
IN_FLATPAK = os.path.exists("/.flatpak-info")


def run_on_host(command: str, timeout: float) -> str:
    """Run a shell command on the host and return its stdout ("" on failure)."""
    argv = ["bash", "-c", command]
    if IN_FLATPAK:
        argv = ["flatpak-spawn", "--host"] + argv
    try:
        result = subprocess.run(argv, capture_output=True, text=True, timeout=timeout,
                                cwd=os.path.expanduser("~"))
        return result.stdout
    except Exception as e:
        log.warning(f"StateKeys: command failed: {command!r}: {e}")
        return ""


class StateCommand(ActionBase):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.shown_state = None              # last shown state, so the icon is only set on change
        self.lock = threading.Lock()   # tick thread and key thread both refresh

    def on_ready(self):
        self.shown_state = None
        self.refresh()

    def on_tick(self):
        self.refresh()

    def on_key_down(self):
        command = (self.get_settings() or {}).get("command")
        if not command:
            return
        # Run off the input thread; show the new state right after the command ends
        def work():
            run_on_host(command, timeout=15)
            self.refresh()
        threading.Thread(target=work, name="StateKeysCommand", daemon=True).start()

    def refresh(self):
        settings = self.get_settings() or {}
        status_command = settings.get("status_command")
        if not status_command:
            return
        with self.lock:
            words = run_on_host(status_command, timeout=3).split()
            state = words[0] if words else ""
            if state == self.shown_state:
                return
            icons = settings.get("icons", {})
            path = icons.get(state) or icons.get("default")
            if not path:
                return
            # set_media silently does nothing unless this action owns the key image
            # ("image-control-action" in the page); do not cache, so it retries later
            if not self.get_is_present() or not self.has_image_control():
                return
            self.shown_state = state
            log.info(f"StateKeys: key {self.input_ident.json_identifier} -> {state or '(empty)'}")
            self.set_media(media_path=os.path.expanduser(path), size=settings.get("icon_size"))

    # GUI: the two commands; icons are set in the page JSON
    def get_config_rows(self):
        settings = self.get_settings() or {}
        command_row = Adw.EntryRow(title="Command on press")
        command_row.set_text(settings.get("command", ""))
        command_row.connect("notify::text", self.on_entry_changed, "command")
        status_row = Adw.EntryRow(title="Status command (first word picks the icon)")
        status_row.set_text(settings.get("status_command", ""))
        status_row.connect("notify::text", self.on_entry_changed, "status_command")
        return [command_row, status_row]

    def on_entry_changed(self, entry, _, key):
        settings = self.get_settings()
        settings[key] = entry.get_text()
        self.set_settings(settings)
        self.shown_state = None   # force an icon refresh with the new commands
