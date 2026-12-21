import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/* ============================================================
 * LoadingOverlay.qml
 * Academic splash/loading gate shown before entering the main hotel scene.
 * Tracks real model readiness while the 3D scene loads underneath.
 * Theme: minimalist red/black.
 * ============================================================ */
Rectangle {
    id: overlay
    anchors.fill: parent
    color: "#0b0b0d"
    visible: opacity > 0.01
    opacity: 1.0
    z: 100

    // Academic cover fields (configurable before submission).
    property string projectTitle: "Hotel OOP Management System"
    property string academicYear: "2026-2027"
    property string studentName: "MESSOUAKA ABDELHAY"
    property string supervisorName: "OKAMI SIFOU"

    // Real asset readiness.
    property bool lobbyReady: false
    property bool managerReady: false
    property string lobbyStatus: "Pending"
    property string managerStatus: "Pending"

    property int timeoutMs: 20000
    property int elapsedMs: 0
    property bool timedOut: false
    property bool autoEnterWhenReady: false

    readonly property bool assetsReady: lobbyReady && managerReady

    signal skipRequested()
    signal timeoutReached()

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        enabled: overlay.visible
        onWheel: (wheel) => { wheel.accepted = true }
    }

    function start() {
        elapsedMs = 0
        timedOut = false
        progressTimer.start()
        console.log("[Loading] splash shown, timeout =", timeoutMs, "ms")
    }

    function stop() {
        progressTimer.stop()
    }

    Timer {
        id: progressTimer
        interval: 100
        repeat: true
        running: false
        onTriggered: {
            overlay.elapsedMs += interval
            if (overlay.elapsedMs >= overlay.timeoutMs && !overlay.timedOut) {
                progressTimer.stop()
                overlay.timedOut = true
                console.warn("[Loading] timeout reached after", overlay.elapsedMs, "ms")
                overlay.timeoutReached()
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 2
        color: "#dc2626"
        opacity: 0.95
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.78, 860)
        spacing: 18

        Label {
            text: "ACADEMIC PROJECT"
            color: "#f87171"
            font.pixelSize: 13
            font.bold: true
            font.letterSpacing: 3
            Layout.alignment: Qt.AlignHCenter
        }

        Label {
            text: overlay.projectTitle
            color: "#f5f5f5"
            font.pixelSize: 34
            font.bold: true
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }

        Label {
            text: "Academic Year: " + overlay.academicYear
            color: "#d4caca"
            font.pixelSize: 16
            Layout.alignment: Qt.AlignHCenter
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#4a151b"
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: infoGrid.implicitHeight + 28
            radius: 10
            color: "#141418"
            border.color: "#3a1518"
            border.width: 1

            GridLayout {
                id: infoGrid
                anchors.fill: parent
                anchors.margins: 14
                columns: 2
                columnSpacing: 18
                rowSpacing: 10

                Label { text: "Student Name"; color: "#b0a8a8"; font.pixelSize: 14 }
                Label { text: overlay.studentName; color: "#f5f5f5"; font.pixelSize: 16; font.bold: true }

                Label { text: "Supervisor Name"; color: "#b0a8a8"; font.pixelSize: 14 }
                Label { text: overlay.supervisorName; color: "#f5f5f5"; font.pixelSize: 16; font.bold: true }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#3a1518"
        }

        Label {
            text: "Loading 3D scene assets"
            color: "#f5f5f5"
            font.pixelSize: 15
            font.bold: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 16
            rowSpacing: 10

            Label { text: "Lobby backdrop"; color: "#d4caca"; font.pixelSize: 14 }
            Label {
                text: overlay.lobbyStatus + "  (restaurant_in_the_evening.glb)"
                color: overlay.lobbyReady ? "#f5f5f5" : (overlay.timedOut ? "#fca5a5" : "#a3a3a3")
                font.pixelSize: 14
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Label { text: "Manager character"; color: "#d4caca"; font.pixelSize: 14 }
            Label {
                text: overlay.managerStatus + "  (man.glb)"
                color: overlay.managerReady ? "#f5f5f5" : (overlay.timedOut ? "#fca5a5" : "#a3a3a3")
                font.pixelSize: 14
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: "#1a1011"
                border.color: "#4a151b"

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    radius: 4
                    color: "#dc2626"
                    width: {
                        const readyCount = (overlay.lobbyReady ? 1 : 0) + (overlay.managerReady ? 1 : 0)
                        const readyRatio = readyCount / 2.0
                        const timeRatio = Math.min(1.0, overlay.elapsedMs / Math.max(1, overlay.timeoutMs))
                        return parent.width * Math.max(readyRatio, timeRatio * 0.9)
                    }
                    Behavior on width { NumberAnimation { duration: 120 } }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: {
                        const readyCount = (overlay.lobbyReady ? 1 : 0) + (overlay.managerReady ? 1 : 0)
                        if (overlay.assetsReady) return "Assets ready"
                        if (overlay.timedOut) return "Timeout reached - fallback available"
                        return "Loading assets (" + readyCount + "/2 ready)"
                    }
                    color: "#b0a8a8"
                    font.pixelSize: 13
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: Math.max(0, Math.ceil((overlay.timeoutMs - overlay.elapsedMs) / 1000)) + "s"
                    color: "#a3a3a3"
                    font.pixelSize: 13
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            Button {
                id: enterButton
                text: overlay.assetsReady ? "Enter Main View" : "Skip / Enter Now"
                highlighted: true
                contentItem: Text {
                    text: parent.text
                    font: parent.font
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    implicitWidth: 180
                    implicitHeight: 44
                    radius: 6
                    color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626")
                    border.color: "#f87171"
                }
                onClicked: {
                    console.log("[Loading] manual enter requested (ready=" + overlay.assetsReady + ")")
                    overlay.skipRequested()
                }
            }
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: overlay.autoEnterWhenReady
                  ? "Auto-enter is enabled when assets are ready. You can also enter manually now."
                  : "Review the cover page, then click the button to enter. The 3D scene loads underneath."
            color: "#a3a3a3"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }
    }

    Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.InOutQuad } }
}
