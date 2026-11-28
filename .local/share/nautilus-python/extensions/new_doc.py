# Right-click on empty space in a folder: "New from template" lists every folder in
# ~/.local/share/doc-templates. Choosing one runs `new-doc <template> <this folder>`.
import os

from gi import require_version

require_version("Nautilus", "4.1")

from gi.repository import GObject, Gio, Nautilus

TEMPLATES = os.path.join(os.environ.get("XDG_DATA_HOME", os.path.expanduser("~/.local/share")), "doc-templates")
NEW_DOC = os.path.expanduser("~/.local/bin/new-doc")


def _templates():
    found = []
    if not os.path.isdir(TEMPLATES):
        return found
    for name in sorted(os.listdir(TEMPLATES)):
        meta = os.path.join(TEMPLATES, name, "meta")
        if not os.path.isfile(meta):
            continue
        label = name
        with open(meta) as f:
            for line in f:
                if line.startswith("label="):
                    label = line[6:].strip()
        found.append((name, label))
    return found


class NewDocMenuProvider(GObject.GObject, Nautilus.MenuProvider):
    def _create(self, _menu, template, folder):
        Gio.Subprocess.new([NEW_DOC, template, folder], Gio.SubprocessFlags.NONE)

    def get_background_items(self, current_folder):
        location = current_folder.get_location()
        folder = location.get_path() if location else None
        templates = _templates()
        if not folder or not templates:
            return []

        top = Nautilus.MenuItem(name="NewDoc::Top", label="New from Template", icon="document-new")
        submenu = Nautilus.Menu()
        top.set_submenu(submenu)
        for name, label in templates:
            item = Nautilus.MenuItem(name=f"NewDoc::{name}", label=label)
            item.connect("activate", self._create, name, folder)
            submenu.append_item(item)
        return [top]
