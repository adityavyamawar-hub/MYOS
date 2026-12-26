# Drift 0.18 build inputs

The rootfs tree supplies the session, logout helper, SDDM files, wallpaper,
shell unit, desktop entries, icon and foot settings. Source files were verified
against the 0.18 administrator image before editing.

The external dependency is the MyOS build of Quickshell v0.3.2 and its matching
Qt modules. The manifest pins every file copied into the image. Use the lab's
/opt/drift/qs or recover the exact runtime from a verified 0.18 SquashFS
(myos/x86_64/airootfs.sfs from the ISO) into an empty directory:

    unsquashfs -d extracted airootfs.sfs opt/drift/qs
    export DRIFT_QS_ROOT="$PWD/extracted/opt/drift/qs"
    manifest="$PWD/quickshell-0.3.2.sha256"
    (cd "$DRIFT_QS_ROOT" && sha256sum -c "$manifest")

The manifest is a binary dependency lock, not a source rebuild of Quickshell.
