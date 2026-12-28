// Drift's on-demand, read-only Settings backend. No socket, daemon or writes.
use std::{env, path::PathBuf, process::{Command, Stdio}};

const PROFILES: [&str; 3] = ["power-saver", "balanced", "performance"];

fn query(args: &[&str], status_query: bool) -> Option<String> {
    let out = Command::new("/usr/bin/timeout")
        .args(["-k", "1", "5"]).args(args)
        .stdin(Stdio::null()).stderr(Stdio::null()).output().ok()?;
    // systemctl is-active returns nonzero for inactive and missing units.
    if !(out.status.success() || (status_query && matches!(out.status.code(), Some(3 | 4)))) {
        return None;
    }
    Some(String::from_utf8(out.stdout).ok()?.trim().to_owned())
}

fn flags(text: &str) -> Option<(bool, bool)> {
    let mut lines = text.lines();
    let active = |s: &str| match s {
        "active" => Some(true),
        "inactive" | "failed" | "unknown" | "activating" | "deactivating"
        | "reloading" | "maintenance" | "refreshing" => Some(false),
        _ => None,
    };
    let pair = (active(lines.next()?)?, active(lines.next()?)?);
    lines.next().is_none().then_some(pair)
}

// Only fixed, recognized values may enter JSON. Unexpected replies fall back
// to the original Python implementation in Preferences.qml.
fn power(list: &str, current: &str, suspend: &str) -> Option<String> {
    if !current.is_empty() && !PROFILES.contains(&current) { return None; }
    let profiles = PROFILES.iter()
        .filter(|p| list.contains(&format!("{p}:")))
        .map(|p| format!(r#""{p}""#)).collect::<Vec<_>>().join(",");
    let allowed = suspend == r#"s "yes""#;
    Some(format!(r#","profiles":[{profiles}],"profile":"{current}","suspend":{allowed}"#))
}

fn state(page: &str) -> Option<String> {
    if !matches!(page, "devices" | "appearance" | "power") { return None; }
    let dir = PathBuf::from(env::var_os("XDG_RUNTIME_DIR")?);
    if !dir.is_absolute() { return None; }
    let confirm = dir.join("drift/pending").try_exists().ok()?;
    let units = query(&["/usr/bin/systemctl", "--user", "is-active",
                        "drift-record", "drift-clips"], true)?;
    let (recording, saving) = flags(&units)?;
    let fields = match page {
        "power" => {
            let list = query(&["/usr/bin/powerprofilesctl", "list"], false).unwrap_or_default();
            let current = query(&["/usr/bin/powerprofilesctl", "get"], false).unwrap_or_default();
            let suspend = query(&["/usr/bin/busctl", "call", "org.freedesktop.login1",
                "/org/freedesktop/login1", "org.freedesktop.login1.Manager", "CanSuspend"], false)
                .unwrap_or_default();
            power(&list, &current, &suspend)?
        }
        "appearance" => {
            let value = query(&["/usr/bin/gsettings", "get",
                "org.gnome.desktop.interface", "color-scheme"], false)?;
            let scheme = value.trim_matches('\'');
            if !matches!(scheme, "default" | "prefer-dark" | "prefer-light") { return None; }
            format!(r#","scheme":"{scheme}""#)
        }
        _ => String::new(),
    };
    Some(format!(r#"{{"confirm":{confirm},"recording":{recording},"saving":{saving}{fields}}}"#))
}

fn main() {
    let args: Vec<_> = env::args().skip(1).collect();
    if let [cmd, page] = &args[..] {
        if cmd == "state" {
            if let Some(json) = state(page) {
                println!("{json}");
                return;
            }
        }
    }
    std::process::exit(1);
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn service_order_and_failure() {
        assert_eq!(flags("active\ninactive"), Some((true, false)));
        assert_eq!(flags("failed\nactive"), Some((false, true)));
        for bad in ["", "active", "a\nb", "active\nactive\nactive"] {
            assert_eq!(flags(bad), None);
        }
    }
    #[test]
    fn suspend_requires_yes() {
        let s = power("balanced:\n  performance:", "balanced", "s \"yes\"").unwrap();
        assert_eq!(s, r#","profiles":["balanced","performance"],"profile":"balanced","suspend":true"#);
        assert_eq!(power("", "", "no").unwrap(), r#","profiles":[],"profile":"","suspend":false"#);
        assert!(power("", "bad\"input", "").is_none());
    }
    #[test]
    fn cannot_change_settings() {
        for name in ["suspend", "clipboard", "set", "profile", "../power"] {
            assert!(state(name).is_none());
        }
    }
}
