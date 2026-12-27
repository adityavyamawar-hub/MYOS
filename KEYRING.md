# Drift 0.18 desktop keyring

The full live image includes gnome-keyring and libsecret. Build a full image
when changing the package set. The older 0.18 repack cannot add packages.
The graphical password login uses Arch's SDDM PAM stack. The VM installer
adds a password hook after initial account setup so a user running passwd
can change the login keyring password at the same time. A reset by an
administrator without the old password may leave the old keyring locked.

The default Electron flags request gnome-libsecret through Arch's launcher.
A version-specific flags file takes precedence. Bundled runtimes and apps
with their own password managers can choose different storage. Never set a
blank password to avoid a prompt. Password-free live sessions have no login
password to unlock a persistent keyring. Use installed SDDM for this test.

## Repeat on a disposable installation

1. Sign in to Drift with a nonempty password. Open Terminal. From a checkout
   run `bash tests/keyring store`. It writes a random test item. Record the
   printed SHA-256 digest. The test never prints the secret.
2. Lock with Super+L. Check a wrong password fails, then unlock. Run
   `bash tests/keyring read`. Repeat after a reboot and after logging out
   and signing in again. Check the digest each time. No keyring prompt
   should be needed. Check that the boot or session identifier changed.
3. Run `passwd` as the signed-in user, then reboot. Verify that the old
   password fails and the new password works. Repeat the read. Check
   `journalctl -b -g gkr-pam` for login events.
4. Run `bash tests/keyring clear` to remove the test item. The expected
   lookup exit code after deletion is 1. The Electron probe also uses the
   normal Electron safe storage service, which can create its own key.

## Observed on a fresh VirtualBox install

The initial store, screen unlock, reboot, logout, second reboot after
changing the password, and final check before deletion all returned the
same digest. Electron 44.11.2 reported gnome_libsecret and passed five
in-memory round trips. The screen lock protected the desktop. This does
not establish that locking the screen locks the keyring independently.
No real credentials, third-party bundled applications, passwordless live
unlock, administrator password reset, or physical hardware were tested.

See [GNOME PAM](https://wiki.gnome.org/Projects/GnomeKeyring/Pam) and
[Electron safeStorage](https://www.electronjs.org/docs/latest/api/safe-storage).
