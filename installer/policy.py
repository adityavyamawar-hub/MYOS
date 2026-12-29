"""Inputs shared by the installer UI and its independent privileged checks."""
from pathlib import Path
from zoneinfo import available_timezones
import grp
import pwd
import re

SOCKET = "/run/drift-setup/control"
LANGUAGES = {"en_US.UTF-8": "English (United States)", "en_GB.UTF-8": "English (United Kingdom)",
             "en_IN": "English (India)", "hi_IN.UTF-8": "हिन्दी", "de_DE.UTF-8": "Deutsch",
             "es_ES.UTF-8": "Español", "fr_FR.UTF-8": "Français"}
KEYS = {"0": "English (US)", "1": "English (UK)", "2": "German", "3": "India"}
ZONES = sorted(z for z in available_timezones() if ("/" in z or z == "UTC")
               and not z.startswith(("right/", "posix/"))
               and re.fullmatch(r"[A-Za-z0-9_+/-]+", z) and Path("/usr/share/zoneinfo", z).is_file())


def account(user, full, hostname, secret):
    if not re.fullmatch("[a-z][a-z0-9_-]{0,30}", user):
        return "Start with a lowercase letter. Use up to 31 letters, digits, dashes or underscores."
    if user != "drift":
        for lookup in (pwd.getpwnam, grp.getgrnam):
            try:
                lookup(user)
            except KeyError:
                continue
            return "That login name is already in use."
        if Path("/home", user).exists():
            return "That home directory is already in use."
    if not (1 <= len(full) <= 50 and full.isprintable() and full.strip() and not set(full) & set(":,")):
        return "Enter your name without commas or colons."
    if not re.fullmatch("[a-z][a-z0-9-]{0,30}[a-z0-9]|[a-z]", hostname) or hostname == "localhost":
        return "Use a short computer name with lowercase letters, numbers and internal dashes."
    if not (10 <= len(secret) <= 128 and secret.isascii() and secret.isprintable()
            and secret.strip() and secret.casefold() != user and ":" not in secret):
        return "Use 10–128 printable US keyboard characters without a colon."
    return ""


def eligible(disk):
    return (re.fullmatch("sd[a-z]", disk["name"]) and disk["type"] == "disk"
            and disk["tran"] == "sata" and disk["model"] == "VBOX HARDDISK"
            and disk["serial"] and not disk["rm"] and not disk["ro"]
            and 16 * 2**30 <= disk["size"] <= 32 * 2**30
            and not disk.get("children") and not any(disk["mountpoints"])
            and not disk["fstype"] and not disk["pttype"]
            and str(disk["disk-seq"]).isdigit())
