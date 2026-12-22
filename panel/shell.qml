import QtQuick
import Quickshell
import Quickshell.Io

PanelWindow {
    id: root

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 64
    exclusiveZone: 64
    color: "transparent"

    property string clockText: Qt.formatDateTime(new Date(), "hh:mm")
    property int activeWorkspace: 1

    Process {
        id: workspaceProcess
        command: ["sh", "-c", "niri msg -j workspaces"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const workspaces = JSON.parse(text);
                    for (let i = 0; i < workspaces.length; ++i) {
                        if (workspaces[i].is_focused) {
                            root.activeWorkspace = workspaces[i].idx;
                            break;
                        }
                    }
                } catch (error) {
                    // Keep the last known workspace if Niri is unavailable.
                }
            }
        }

        function refresh() {
            if (!running)
                start();
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.clockText = Qt.formatDateTime(new Date(), "hh:mm")
    }

    Timer {
        interval: 500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: workspaceProcess.refresh()
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        color: "#f7f7f7"
        border.color: "#111111"
        border.width: 2

        // Left side: NOVA mark and the currently focused Niri workspace.
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 26

            Text {
                text: "A"
                color: "#080808"
                font.family: "Sans Serif"
                font.pixelSize: 43
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                width: 48
                height: 48
                color: "transparent"
                border.color: "#111111"
                border.width: 2
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: String(root.activeWorkspace)
                    color: "#080808"
                    font.family: "monospace"
                    font.pixelSize: 34
                }
            }
        }

        // Center: hand-drawn 5x7 dot-matrix clock, no external font required.
        Canvas {
            id: clockCanvas
            width: 206
            height: 38
            anchors.centerIn: parent

            property var glyphs: ({
                "0": ["01110","10001","10011","10101","11001","10001","01110"],
                "1": ["00100","01100","00100","00100","00100","00100","01110"],
                "2": ["01110","10001","00001","00010","00100","01000","11111"],
                "3": ["11110","00001","00001","01110","00001","00001","11110"],
                "4": ["00010","00110","01010","10010","11111","00010","00010"],
                "5": ["11111","10000","10000","11110","00001","00001","11110"],
                "6": ["01110","10000","10000","11110","10001","10001","01110"],
                "7": ["11111","00001","00010","00100","01000","01000","01000"],
                "8": ["01110","10001","10001","01110","10001","10001","01110"],
                "9": ["01110","10001","10001","01111","00001","00001","01110"],
                ":": ["00000","00100","00100","00000","00100","00100","00000"]
            })

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);

                const step = 5;
                const radius = 1.65;
                const charWidth = 6 * step;
                const totalWidth = 5 * charWidth + step;
                const startX = (width - totalWidth) / 2;
                const startY = 2;

                ctx.fillStyle = "#111111";
                for (let c = 0; c < root.clockText.length; ++c) {
                    const glyph = glyphs[root.clockText[c]];
                    if (!glyph)
                        continue;

                    for (let y = 0; y < 7; ++y) {
                        for (let x = 0; x < 5; ++x) {
                            if (glyph[y][x] === "1") {
                                ctx.beginPath();
                                ctx.arc(startX + c * charWidth + x * step + radius,
                                        startY + y * step + radius,
                                        radius, 0, Math.PI * 2);
                                ctx.fill();
                            }
                        }
                    }
                }
            }

            Connections {
                target: root
                function onClockTextChanged() {
                    clockCanvas.requestPaint();
                }
            }

            Component.onCompleted: requestPaint()
        }
    }
}
