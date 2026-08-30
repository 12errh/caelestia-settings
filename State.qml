pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string hyprDir: `${home}/.config/hypr`
    readonly property string backupDir: `${home}/.config/caelestia-settings-backups`

    // ---- shell.json ---------------------------------------------------------
    property var shellConfig: ({})
    property bool shellLoaded: false

    function backup(name) {
        Quickshell.execDetached(["sh", "-c",
            `mkdir -p '${root.backupDir}' && cp -a '${name}' '${root.backupDir}/$(date +%Y%m%d-%H%M%S)-$(basename '${name}')'`]);
    }

    function saveShell() {
        backup(`${home}/.config/caelestia/shell.json`);
        shellFile.setText(JSON.stringify(shellConfig, null, 4));
        toast("shell.json saved — shell reloads automatically");
    }

    function setCfg(path, value) {
        const parts = path.split(".");
        let o = shellConfig;
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof o[parts[i]] !== "object" || o[parts[i]] === null)
                o[parts[i]] = {};
            o = o[parts[i]];
        }
        o[parts[parts.length - 1]] = value;
        saveShell();
    }

    // ---- keybinds -----------------------------------------------------------
    property var systemBinds: []   // parsed from hyprland.conf (read-only here)
    property var managedBinds: []  // owned by this app -> keybinds.conf
    property string keybindsPath: `${hyprDir}/keybinds.conf`

    function parseVars(confText) {
        const vars = {};
        confText.split("\n").forEach(l => {
            const m = l.match(/^\s*\$([A-Za-z0-9_]+)\s*=\s*(.+?)\s*$/);
            if (m) vars["$" + m[1]] = m[2].trim();
        });
        return vars;
    }

    function normMods(mods, vars) {
        const out = new Set();
        mods.trim().split(/\s+/).filter(Boolean).forEach(m => {
            if (vars[m]) return normMods(vars[m], vars).forEach(x => out.add(x));
            out.add(m.toUpperCase());
        });
        return [...out].sort().join("+");
    }

    function parseBinds(confText, managed, vars) {
        const res = [];
        confText.split("\n").forEach((l, i) => {
            const m = l.match(/^\s*bind[a-z]*\s*=\s*([^,]+),([^,]+),(.+?)\s*(#.*)?$/);
            if (!m) return;
            const rest = m[3].trim();
            const sp = rest.indexOf(" ");
            const dispatch = sp < 0 ? rest : rest.slice(0, sp);
            const arg = sp < 0 ? "" : rest.slice(sp + 1).trim();
            res.push({
                mods: normMods(m[1], vars),
                key: m[2].trim().toUpperCase(),
                dispatch,
                arg,
                desc: (m[4] ?? "").replace(/^#\s*/, "").trim(),
                line: l.trim(),
                managed
            });
        });
        return res;
    }

    function loadBinds() {
        hyprConfView.reload();
        kbFileView.reload();
    }

    function keybindsConfText() {
        let t = "# Keybinds managed by caelestia-settings\n";
        t += "# Hand edits are fine, but the settings app may rewrite this file.\n\n";
        managedBinds.forEach(b => {
            const line = `bind = ${b.mods || ""}, ${b.key}, ${b.dispatch}${b.arg ? " " + b.arg : ""}`;
            t += line + (b.desc ? `  # ${b.desc}` : "") + "\n";
        });
        return t;
    }

    function saveBinds() {
        backup(keybindsPath);
        kbFileView.setText(keybindsConfText());
        toast("keybinds.conf written");
        reloadHyprland();
    }

    function findConflict(mods, key, skipIndex) {
        const n = normMods(mods, {}), k = key.toUpperCase();
        const all = [...systemBinds, ...managedBinds];
        for (let i = 0; i < all.length; i++) {
            if (skipIndex !== undefined && i === skipIndex)
                continue;
            if (all[i].mods === n && all[i].key === k)
                return all[i];
        }
        return null;
    }

    // ---- one-shot command helpers -------------------------------------------
    property string toastText: ""
    signal toast(string msg)

    function reloadHyprland() {
        hyprctlReload.command = ["hyprctl", "reload"];
        hyprctlReload.running = true;
    }

    Process {
        id: hyprctlReload
        stdout: StdioCollector {}
        onExited: (code) => root.toast(code === 0 ? "Hyprland reloaded" : "hyprctl reload failed")
    }

    // hyprland.conf source -----------------------------------------------------
    FileView {
        id: hyprConfView
        path: `${root.hyprDir}/hyprland.conf`
        onLoaded: {
            const t = text();
            const vars = root.parseVars(t);
            root.systemBinds = root.parseBinds(t, false, vars);
            // ensure keybinds.conf is sourced once
            if (!/source\s*=.*keybinds\.conf/.test(t)) {
                root.toast("adding keybinds.conf source to hyprland.conf");
                hyprConfAppend.running = true;
            }
        }
    }

    Process {
        id: hyprConfAppend
        command: ["sh", "-c",
            `printf '\n# Keybinds managed by caelestia-settings\nsource = ~/.config/hypr/keybinds.conf\n' >> '${root.hyprDir}/hyprland.conf'`]
        onExited: root.reloadHyprland()
    }

    // keybinds.conf -------------------------------------------------------------
    FileView {
        id: kbFileView
        path: root.keybindsPath
        watchChanges: false
        onLoaded: {
            const vars = {};
            const t = text() ?? "";
            root.managedBinds = root.parseBinds(t, true, vars);
        }
        Component.onCompleted: {
            // create file if missing so setText never fails
            Quickshell.execDetached(["sh", "-c", `touch '${root.keybindsPath}'`]);
        }
    }

    // shell.json -----------------------------------------------------------------
    FileView {
        id: shellFile
        path: `${root.home}/.config/caelestia/shell.json`
        watchChanges: false
        onLoaded: {
            try {
                root.shellConfig = JSON.parse(text());
            } catch (e) {
                root.shellConfig = {};
                root.toast("shell.json parse error — starting empty");
            }
            root.shellLoaded = true;
        }
    }

    Component.onCompleted: loadBinds()
}
