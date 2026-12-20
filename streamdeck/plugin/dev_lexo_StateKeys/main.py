"""
State Keys - local StreamController plugin (nixos-desktop repo, task_010).

One action, "State Command": a key press runs a command on the host, and once a
second a status command picks the key icon (for example a mic with or without a
slash). Lives in the repo under streamdeck/plugin/ and is symlinked into
~/.var/app/com.core447.StreamController/data/plugins/.
"""

from src.backend.PluginManager.PluginBase import PluginBase
from src.backend.PluginManager.ActionHolder import ActionHolder
from src.backend.DeckManagement.InputIdentifier import Input
from src.backend.PluginManager.ActionInputSupport import ActionInputSupport

from .actions.StateCommand import StateCommand


class StateKeysPlugin(PluginBase):
    def __init__(self):
        super().__init__()

        # The only action: command on press, icon from a status command
        self.add_action_holder(ActionHolder(
            plugin_base=self,
            action_base=StateCommand,
            action_id_suffix="StateCommand",
            action_name="State Command",
            action_support={
                Input.Key: ActionInputSupport.SUPPORTED,
                Input.Dial: ActionInputSupport.UNSUPPORTED,
                Input.Touchscreen: ActionInputSupport.UNSUPPORTED,
            },
        ))

        # Name, version and app version come from manifest.json
        self.register()
