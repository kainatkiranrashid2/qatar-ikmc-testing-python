import sys
from pathlib import Path


def get_base_dir() -> Path:
    """Writable directory the app lives alongside (for logs, debug output),
    whether running from source or as a frozen PyInstaller bundle. cwd is not
    reliable here since it depends on how the process/service was launched."""
    if getattr(sys, "frozen", False):
        return Path(sys.executable).resolve().parent
    return Path(__file__).resolve().parent


def get_resource_dir() -> Path:
    """Root for bundled read-only resources (e.g. model weights). Under a
    frozen onedir build this is the PyInstaller _internal directory
    (sys._MEIPASS); from source it's the project root."""
    if getattr(sys, "frozen", False):
        return Path(sys._MEIPASS).resolve()
    return Path(__file__).resolve().parent
