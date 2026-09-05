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
        const d = new Date();
        const pad = n => String(n).padStart(2, "0");
        const stamp = `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}-${pad(d.getHours())}${pad(d.getMinutes())}${pad(d.getSeconds())}`;
        const dest = `${root.backupDir}/${stamp}-${name.split("/").pop()}`;
        Quickshell.execDetached(["sh", "-c", `mkdir -p '${root.backupDir}' && cp -a '${name}' '${dest}'`]);
    }

    function saveShell() {
        if (!shellLoaded || !shellConfig)
            return;
        saveTimer.restart();
    }

    function saveShellNow() {
        if (!shellLoaded || !shellConfig)
            return;
        backup(`${home}/.config/caelestia/shell.json`);
        shellFile.setText(JSON.stringify(shellConfig, null, 4));
        toast("shell.json saved — shell reloads automatically");
    }

    Timer {
        id: saveTimer
        interval: 400
        onTriggered: root.saveShellNow()
    }

    function flush() {
        if (saveTimer.running) {
            saveTimer.stop();
            saveShellNow();
        }
    }

    function setCfg(path, value) {
        if (!shellLoaded || !shellConfig)
            return;
        const parts = path.split(".");
        const c = JSON.parse(JSON.stringify(shellConfig));
        let o = c;
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof o[parts[i]] !== "object" || o[parts[i]] === null)
                o[parts[i]] = {};
            o = o[parts[i]];
        }
        o[parts[parts.length - 1]] = value;
        shellConfig = c;
        saveShell();
    }

    function getCfg(path, fallback) {
        let o = shellConfig;
        if (!o)
            return fallback;
        for (const p of path.split(".")) {
            if (o == null || typeof o !== "object" || !(p in o))
                return fallback;
            o = o[p];
        }
        return o === undefined ? fallback : o;
    }

    function setInArray(arrayPath, id, key, value) {
        if (!shellLoaded || !shellConfig)
            return;
        const c = JSON.parse(JSON.stringify(shellConfig));
        const parts = arrayPath.split(".");
        let o = c;
        for (let i = 0; i < parts.length - 1; i++) {
            if (typeof o[parts[i]] !== "object" || o[parts[i]] === null)
                return;
            o = o[parts[i]];
        }
        const list = o[parts[parts.length - 1]];
        if (!Array.isArray(list))
            return;
        for (const e of list)
            if (e?.id === id) {
                e[key] = value;
                shellConfig = c;
                saveShell();
                return;
            }
    }

    function isInArray(arrayPath, id, key, fallback) {
        const arr = getCfg(arrayPath, []);
        if (Array.isArray(arr))
            for (const e of arr)
                if (e?.id === id && e[key] !== undefined)
                    return !!e[key];
        return fallback;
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
            if (vars[m]) {
                normMods(vars[m], vars).split("+").filter(Boolean).forEach(x => out.add(x));
                return;
            }
            out.add(m.toUpperCase());
        });
        return [...out].sort().join("+");
    }

    // Split a bind's "rest" (everything after mods+key) into dispatcher and arg.
    // Accepts both the canonical comma form ("exec, flatpak run x") and the
    // legacy space form ("exec flatpak run x") so hand-written binds still read.
    function splitDispatcher(rest) {
        rest = rest.trim();
        const comma = rest.match(/^([^\s,]+)\s*,\s*([\s\S]*)$/);
        if (comma)
            return { dispatch: comma[1], arg: comma[2].trim() };
        const space = rest.match(/^(\S+)\s+([\s\S]*)$/);
        if (space)
            return { dispatch: space[1], arg: space[2].trim() };
        return { dispatch: rest, arg: "" };
    }

    function parseBinds(confText, managed, vars) {
        const res = [];
        confText.split("\n").forEach((l, i) => {
            const m = l.match(/^\s*bind[a-z]*\s*=\s*([^,]+),([^,]+),(.+?)\s*(#.*)?$/);
            if (!m) return;
            const d = root.splitDispatcher(m[3]);
            res.push({
                mods: normMods(m[1], vars),
                key: m[2].trim().toUpperCase(),
                dispatch: d.dispatch,
                arg: d.arg,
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
            // Hyprland treats everything after the second comma as the dispatcher
            // name, so dispatcher args MUST be comma-separated: "exec, cmd args".
            // A space ("exec cmd args") makes Hyprland look for a dispatcher called
            // "exec cmd args" and fail the whole file.
            const line = `bind = ${b.mods || ""}, ${b.key}, ${b.dispatch}${b.arg ? ", " + b.arg : ""}`;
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
        hyprctlReload.running = false;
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
