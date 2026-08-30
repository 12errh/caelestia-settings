import QtQuick
import QtQuick.Controls
import ".."
import "../components"

Column {
    id: root
    spacing: 14

    PageHeader {
        title: "Appearance"
        subtitle: "shell.json · the shell reloads live when you save"
    }

    ScrollView {
        width: parent.width
        height: parent.height - root.spacing - 40
        contentWidth: availableWidth
        clip: true

        Column {
            width: parent.width
            spacing: 14

            Card {
                title: "Transparency"
                SettingRow {
                    label: "Enable transparency"
                    control: Toggle {
                        checked: State.shellConfig?.appearance?.transparency?.enabled ?? false
                        onToggled: {
                            State.setCfg("appearance.transparency.enabled", checked);
                            State.saveShell();
                        }
                    }
                }
                SettingRow {
                    label: "Base"
                    desc: "Desktop background opacity"
                    control: NumBox {
                        from: 0; to: 100; stepSize: 5
                        value: Math.round((State.shellConfig?.appearance?.transparency?.base ?? 0.85) * 100)
                        onValueModified: {
                            State.setCfg("appearance.transparency.base", value / 100);
                            State.saveShell();
                        }
                    }
                }
                SettingRow {
                    label: "Layers"
                    desc: "Bar / drawer opacity"
                    control: NumBox {
                        from: 0; to: 100; stepSize: 5
                        value: Math.round((State.shellConfig?.appearance?.transparency?.layers ?? 0.4) * 100)
                        onValueModified: {
                            State.setCfg("appearance.transparency.layers", value / 100);
                            State.saveShell();
                        }
                    }
                }
            }

            Card {
                title: "Scales"
                SettingRow {
                    label: "Rounding scale"
                    control: NumBox {
                        from: 1; to: 400; stepSize: 5
                        value: (State.shellConfig?.appearance?.rounding?.scale ?? 1) * 100
                        onValueModified: { State.setCfg("appearance.rounding.scale", value / 100); }
                    }
                }
                SettingRow {
                    label: "Spacing scale"
                    control: NumBox {
                        from: 1; to: 400; stepSize: 5
                        value: (State.shellConfig?.appearance?.spacing?.scale ?? 1) * 100
                        onValueModified: { State.setCfg("appearance.spacing.scale", value / 100); }
                    }
                }
                SettingRow {
                    label: "Animation duration scale"
                    desc: "> 1 = slower, smoother (yours: 1.4)"
                    control: NumBox {
                        from: 1; to: 500; stepSize: 5
                        value: (State.shellConfig?.appearance?.anim?.durations?.scale ?? 1) * 100
                        onValueModified: { State.setCfg("appearance.anim.durations.scale", value / 100); }
                    }
                }
                SettingRow {
                    label: "Font scale"
                    control: NumBox {
                        from: 50; to: 200; stepSize: 1
                        value: Math.round((State.shellConfig?.appearance?.font?.scale ?? 1) * 100)
                        onValueModified: { State.setCfg("appearance.font.scale", value / 100); }
                    }
                }
            }

            Card {
                title: "Fonts"
                SettingRow {
                    label: "Body font"
                    control: TextInput {
                        text: State.shellConfig?.appearance?.font?.body?.family ?? ""
                        color: Theme.onSurface; font.pixelSize: 12
                        width: 180
                        onEditingFinished: root ? null : null
                        onAccepted: { State.setCfg("appearance.font.body.family", text); focus = false; }
                        Rectangle { anchors.fill: parent; radius: 10; color: Theme.surfaceHighest; z: -1 }
                    }
                }
                SettingRow {
                    label: "Mono font"
                    control: TextInput {
                        text: State.shellConfig?.appearance?.font?.mono?.family ?? ""
                        color: Theme.onSurface; font.pixelSize: 12
                        width: 180
                        onAccepted: { State.setCfg("appearance.font.mono.family", text); focus = false; }
                        Rectangle { anchors.fill: parent; radius: 10; color: Theme.surfaceHighest; z: -1 }
                    }
                }
            }
        }
    }
}
