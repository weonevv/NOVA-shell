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

    implicitHeight: 42
    exclusiveZone: 42
    color: "transparent"

    property string clockText: Qt.formatDateTime(new Date(), "hh:mm")
    property int activeWorkspace: 1

    Process {
        id: workspaceProcess
        command: ["niri", "msg", "--json", "workspaces"]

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
                    // Keep the last valid workspace number.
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

    // Poll Niri's workspace state. The previous command used a short option
    // that is not accepted by every Niri version.
    Timer {
        interval: 300
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: workspaceProcess.refresh()
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        color: "#f7f7f7"
        border.color: "#111111"
        border.width: 1

        // Arch Linux mark.
        Canvas {
            id: archLogo
            width: 25
            height: 30
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "#080808";
                ctx.beginPath();
                ctx.moveTo(12.5, 1);
                ctx.lineTo(2, 28);
                ctx.lineTo(7, 25);
                ctx.lineTo(10, 18);
                ctx.lineTo(15, 18);
                ctx.lineTo(18, 25);
                ctx.lineTo(23, 28);
                ctx.lineTo(12.5, 1);
                ctx.closePath();
                ctx.fill();

                // Small cutout gives the familiar Arch-like inner notch.
                ctx.globalCompositeOperation = "destination-out";
                ctx.beginPath();
                ctx.ellipse(12.5, 21, 2.2, 3.2, 0, 0, Math.PI * 2);
                ctx.fill();
                ctx.globalCompositeOperation = "source-over";
            }

            Component.onCompleted: requestPaint()
        }

        // Focused workspace number, rendered in the same dot-matrix style.
        Rectangle {
            id: workspaceFrame
            width: 30
            height: 30
            anchors.left: archLogo.right
            anchors.leftMargin: 13
            anchors.verticalCenter: parent.verticalCenter
            color: "transparent"
            border.color: "#111111"
            border.width: 1

            Canvas {
                id: workspaceCanvas
                anchors.centerIn: parent
                width: 18
                height: 20

                property var digits: ({
                    "0": ["111","101","101","101","111"],
                    "1": ["010","110","010","010","111"],
                    "2": ["111","001","111","100","111"],
                    "3": ["111","001","111","001","111"],
                    "4": ["101","101","111","001","001"],
                    "5": ["111","100","111","001","111"],
                    "6": ["111","100","111","101","111"],
                    "7": ["111","001","010","010","010"],
                    "8": ["111","101","111","101","111"],
                    "9": ["111","101","111","001","111"]
                })

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    const pattern = digits[String(root.activeWorkspace)] || digits["1"];
                    const dot = 3;
                    ctx.fillStyle = "#111111";
                    for (let y = 0; y < 5; ++y) {
                        for (let x = 0; x < 3; ++x) {
                            if (pattern[y][x] === "1") {
                                ctx.beginPath();
                                ctx.arc(x * 6 + 1.5, y * 4 + 2, 1.5, 0, Math.PI * 2);
                                ctx.fill();
                            }
                        }
                    }
                }

                Connections {
                    target: root
                    function onActiveWorkspaceChanged() {
                        workspaceCanvas.requestPaint();
                    }
                }

                Component.onCompleted: requestPaint()
            }
        }

        // Centered 3x5 dot-matrix clock.
        Canvas {
            id: clockCanvas
            width: 116
            height: 24
            anchors.centerIn: parent

            property var glyphs: ({
                "0": ["111","101","101","101","111"],
                "1": ["010","110","010","010","111"],
                "2": ["111","001","111","100","111"],
                "3": ["111","001","111","001","111"],
                "4": ["101","101","111","001","001"],
                "5": ["111","100","111","001","111"],
                "6": ["111","100","111","101","111"],
                "7": ["111","001","010","010","010"],
                "8": ["111","101","111","101","111"],
                "9": ["111","101","111","001","111"],
                ":": ["000","010","000","010","000"]
            })

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const dot = 2.2;
                const pitch = 5;
                const charWidth = 4 * pitch;
                const totalWidth = root.clockText.length * charWidth - pitch;
                const startX = (width - totalWidth) / 2;
                const startY = 2;
                ctx.fillStyle = "#111111";

                for (let c = 0; c < root.clockText.length; ++c) {
                    const pattern = glyphs[root.clockText[c]];
                    if (!pattern)
                        continue;
                    for (let y = 0; y < 5; ++y) {
                        for (let x = 0; x < 3; ++x) {
                            if (pattern[y][x] === "1") {
                                ctx.beginPath();
                                ctx.arc(startX + c * charWidth + x * pitch + dot / 2,
                                        startY + y * 4 + dot / 2,
                                        dot / 2, 0, Math.PI * 2);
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
