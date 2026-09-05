import QtQuick
import ".."
import "../components"

PageBase {
    title: "Bar & Panels"
    subtitle: "shell.json · bar layout, workspaces, clock and tray"
    icon: "dock_to_bottom"

    SectionHeader { text: "Bar entries (left to right)"; first: true }

    Repeater {
        model: Store.getCfg("bar.entries", [])

        delegate: SettingRow {
            id: entryRow
            required property var modelData
            required property int index

            readonly property var entries: Store.getCfg("bar.entries", [])
            readonly property int count: entries.length

            first: index === 0
            last: index === count - 1

            label: modelData.id ?? "?"
            subtext: modelData.id === "spacer" ? "Fixed spacing" : ""

            Toggle {
                visible: entryRow.modelData.id !== "spacer"
                checked: entryRow.modelData.enabled ?? false
                onToggled: checked => Store.setInArray("bar.entries", entryRow.modelData.id, "enabled", checked)
            }
        }
    }

    SectionHeader { text: "Workspaces" }

    SettingRow {
        first: true
        label: "Shown workspaces"
        subtext: "Number of workspace buttons"
        Stepper {
            from: 1; to: 10; stepSize: 1
            value: Store.getCfg("bar.workspaces.shown", 5)
            onModified: v => Store.setCfg("bar.workspaces.shown", Math.round(v))
        }
    }
    SettingRow {
        label: "Show window icons"
        subtext: "Window icons on workspace buttons"
        Toggle {
            checked: Store.getCfg("bar.workspaces.showWindows", true)
            onToggled: checked => Store.setCfg("bar.workspaces.showWindows", checked)
        }
    }
    SettingRow {
        last: true
        label: "Active indicator"
        subtext: "Highlight the active workspace"
        Toggle {
            checked: Store.getCfg("bar.workspaces.activeIndicator", true)
            onToggled: checked => Store.setCfg("bar.workspaces.activeIndicator", checked)
        }
    }

    SectionHeader { text: "Behaviour" }

    SettingRow {
        first: true
        label: "Persistent bar"
        subtext: "Keep the bar visible while no windows are open"
        Toggle {
            checked: Store.getCfg("bar.persistent", true)
            onToggled: checked => Store.setCfg("bar.persistent", checked)
        }
    }
    SettingRow {
        label: "Show on hover"
        subtext: "Reveal hidden bar on hover"
        Toggle {
            checked: Store.getCfg("bar.showOnHover", true)
            onToggled: checked => Store.setCfg("bar.showOnHover", checked)
        }
    }
    SettingRow {
        last: true
        label: "Popouts"
        subtext: "Click-to-open popouts for tray and status"
        Toggle {
            checked: Store.getCfg("bar.popouts.tray", true)
            onToggled: checked => {
                Store.setCfg("bar.popouts.tray", checked);
                Store.setCfg("bar.popouts.statusIcons", checked);
                Store.setCfg("bar.popouts.activeWindow", checked);
            }
        }
    }

    SectionHeader { text: "Clock" }

    SettingRow {
        first: true
        label: "Show date"
        Toggle {
            checked: Store.getCfg("bar.clock.showDate", false)
            onToggled: checked => Store.setCfg("bar.clock.showDate", checked)
        }
    }
    SettingRow {
        label: "Show icon"
        Toggle {
            checked: Store.getCfg("bar.clock.showIcon", true)
            onToggled: checked => Store.setCfg("bar.clock.showIcon", checked)
        }
    }
    SettingRow {
        last: true
        label: "Background"
        subtext: "Give the clock a rounded background"
        Toggle {
            checked: Store.getCfg("bar.clock.background", false)
            onToggled: checked => Store.setCfg("bar.clock.background", checked)
        }
    }

    SectionHeader { text: "Active window" }

    SettingRow {
        first: true
        label: "Compact"
        subtext: "Only show the window title"
        Toggle {
            checked: Store.getCfg("bar.activeWindow.compact", false)
            onToggled: checked => Store.setCfg("bar.activeWindow.compact", checked)
        }
    }
    SettingRow {
        last: true
        label: "Show on hover"
        subtext: "Reveal the title when hovering the bar"
        Toggle {
            checked: Store.getCfg("bar.activeWindow.showOnHover", true)
            onToggled: checked => Store.setCfg("bar.activeWindow.showOnHover", checked)
        }
    }
}
