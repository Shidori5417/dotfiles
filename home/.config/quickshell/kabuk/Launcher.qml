import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// Uygulama başlatıcı ve pano geçmişi.
//  - Bulanık arama (alt dizi eşleşmesi + sık kullanılanlara bonus)
//  - Açılış sayıları ~/.local/state/kabuk/launches.json içinde tutulur
//  - Pano modu cliphist geçmişini listeler, seçileni panoya kopyalar
Scope {
    id: root

    readonly property bool open: State.launcherMode !== ""
    readonly property bool clipMode: State.launcherMode === "clip"
    property string query: ""
    property var clipLines: []
    property var launches: ({})

    function close() {
        State.launcherMode = "";
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            State.launcherMode = State.launcherMode === "apps" ? "" : "apps";
        }
        function clipboard(): void {
            State.launcherMode = State.launcherMode === "clip" ? "" : "clip";
        }
    }

    // Her açılışta ve mod değişiminde aramayı sıfırla
    onLauncherModeChanged: {
        input.text = "";
        list.currentIndex = 0;
        if (clipMode)
            clipProc.running = true;
        if (open)
            input.forceActiveFocus();
    }
    readonly property string launcherMode: State.launcherMode

    // --- Pano geçmişi ------------------------------------------------------
    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.clipLines = text.split("\n").filter(l => l.length > 0)
        }
    }

    // --- Açılış sayıları (sık kullanılan uygulamalar üstte) ----------------
    FileView {
        id: launchesFile
        path: Quickshell.env("HOME") + "/.local/state/kabuk/launches.json"
        onLoaded: {
            try {
                root.launches = JSON.parse(text());
            } catch (e) {
                root.launches = {};
            }
        }
    }

    function recordLaunch(id) {
        const l = Object.assign({}, launches);
        l[id] = (l[id] ?? 0) + 1;
        launches = l;
        Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.local/state/kabuk"]);
        launchesFile.setText(JSON.stringify(l));
    }

    // --- Arama -------------------------------------------------------------
    // Sorgunun harfleri sırayla geçiyorsa puan verir; ardışık ve kelime başı
    // eşleşmeler daha değerlidir. Eşleşme yoksa -1.
    function fuzzy(text, q) {
        if (q.length === 0) return 0;
        text = text.toLowerCase();
        let score = 0, ti = 0, streak = 0;
        for (let qi = 0; qi < q.length; qi++) {
            const ch = q[qi];
            let found = false;
            while (ti < text.length) {
                if (text[ti] === ch) {
                    found = true;
                    streak++;
                    score += 1 + streak * 2 + (ti === 0 || " -_.".includes(text[ti - 1]) ? 6 : 0);
                    ti++;
                    break;
                }
                streak = 0;
                ti++;
            }
            if (!found) return -1;
        }
        if (text.startsWith(q)) score += 20;
        return score - text.length * 0.05;
    }

    readonly property var results: {
        const q = query.trim().toLowerCase();
        if (clipMode) {
            return clipLines
                .map(line => ({ line: line, text: line.replace(/^\d+\t/, ""), score: fuzzy(line, q) }))
                .filter(r => r.score >= 0)
                .slice(0, 100);
        }
        return DesktopEntries.applications.values
            .filter(e => !e.noDisplay)
            .map(e => {
                let s = fuzzy(e.name, q);
                const extra = Math.max(fuzzy(e.genericName ?? "", q), fuzzy((e.keywords ?? []).join(" "), q));
                if (s < 0 && extra >= 0) s = extra * 0.5;
                if (s >= 0) s += Math.log2(1 + (root.launches[e.id] ?? 0)) * 4;
                return { entry: e, score: s };
            })
            .filter(r => r.score >= 0)
            .sort((x, y) => y.score - x.score || x.entry.name.localeCompare(y.entry.name))
            .slice(0, 50);
    }

    function activate(r) {
        if (!r) return;
        if (clipMode) {
            Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", r.line]);
        } else {
            const e = r.entry;
            recordLaunch(e.id);
            if (e.runInTerminal)
                State.run(["footclient"].concat(e.command));
            else
                State.run([e.id + ".desktop"]);
        }
        close();
    }

    // --- Pencere -----------------------------------------------------------
    PanelWindow {
        visible: root.open
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.a("#000000", 0.25)
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "kabuk-launcher"

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }

        Rectangle {
            id: box
            width: 600
            height: 460
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.18
            radius: Theme.radius + 4
            color: Theme.a(Theme.bg, 0.92)
            border.width: 1
            border.color: Theme.a(Theme.fg, 0.08)

            MouseArea { anchors.fill: parent } // dışarı tıklama sayılmasın

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: Theme.radius
                    color: Theme.surface

                    Text {
                        id: prompt
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.clipMode ? "󰅍" : "󰍉"
                        color: Theme.accent
                        font.family: Theme.mono
                        font.pixelSize: 18
                    }

                    TextInput {
                        id: input
                        anchors.left: prompt.right
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.fg
                        selectionColor: Theme.accent
                        font.family: Theme.font
                        font.pixelSize: 16
                        focus: root.open
                        onTextChanged: {
                            root.query = text;
                            list.currentIndex = 0;
                        }

                        Text {
                            visible: input.text.length === 0
                            text: root.clipMode ? "Pano geçmişinde ara…" : "Uygulama ara…"
                            color: Theme.muted
                            font: input.font
                        }

                        Keys.onPressed: event => {
                            switch (event.key) {
                            case Qt.Key_Escape:
                                root.close();
                                break;
                            case Qt.Key_Down:
                                list.incrementCurrentIndex();
                                break;
                            case Qt.Key_Up:
                                list.decrementCurrentIndex();
                                break;
                            case Qt.Key_Tab:
                                State.launcherMode = root.clipMode ? "apps" : "clip";
                                break;
                            case Qt.Key_Return:
                            case Qt.Key_Enter:
                                root.activate(root.results[list.currentIndex]);
                                break;
                            default:
                                if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_J)
                                    list.incrementCurrentIndex();
                                else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_K)
                                    list.decrementCurrentIndex();
                                else
                                    return;
                            }
                            event.accepted = true;
                        }
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: root.results
                    highlightMoveDuration: 80
                    boundsBehavior: Flickable.StopAtBounds

                    highlight: Rectangle {
                        radius: Theme.radius - 2
                        color: Theme.a(Theme.accent, 0.16)
                    }

                    delegate: MouseArea {
                        id: row
                        required property var modelData
                        required property int index

                        width: list.width
                        height: 44
                        hoverEnabled: true
                        onEntered: list.currentIndex = index
                        onClicked: root.activate(modelData)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 12

                            IconImage {
                                visible: !root.clipMode
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                source: root.clipMode ? "" : Quickshell.iconPath(row.modelData.entry.icon, "application-x-executable")
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                Text {
                                    Layout.fillWidth: true
                                    text: root.clipMode ? row.modelData.text : row.modelData.entry.name
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    color: Theme.fg
                                    font.family: root.clipMode ? Theme.mono : Theme.font
                                    font.pixelSize: root.clipMode ? 13 : 14
                                }
                                Text {
                                    Layout.fillWidth: true
                                    visible: !root.clipMode && text !== ""
                                    text: root.clipMode ? "" : (row.modelData.entry.comment || row.modelData.entry.genericName || "")
                                    elide: Text.ElideRight
                                    color: Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: "↑↓ / Ctrl+J K  seç    Enter  aç    Tab  " + (root.clipMode ? "uygulamalar" : "pano") + "    Esc  kapat"
                    color: Theme.a(Theme.muted, 0.8)
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
        }
    }
}
