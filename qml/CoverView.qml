import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#100f11"

    property bool lobbyReady: false
    property bool managerReady: false
    property string lobbyStatus: "Pending"
    property string managerStatus: "Pending"
    property string previewImageUrl: ""
    property bool previewImageAvailable: false
    property bool audioMuted: false

    signal enterRequested()
    signal toggleMuteRequested()

    readonly property int readyCount: (lobbyReady ? 1 : 0) + (managerReady ? 1 : 0)
    readonly property bool narrow: width < 980
    readonly property bool veryNarrow: width < 700
    readonly property real pageMargin: Math.max(14, Math.min(28, width * 0.028))
    readonly property real titleSize: Math.max(30, Math.min(56, width * (narrow ? 0.082 : 0.045)))
    readonly property real subtitleSize: Math.max(14, Math.min(16, width * 0.016))

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#211317" }
            GradientStop { position: 0.45; color: "#100f11" }
            GradientStop { position: 1.0; color: "#100f11" }
        }
        opacity: 0.9
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 76
            color: "#110f11"
            border.color: "#32272a"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.pageMargin
                anchors.rightMargin: root.pageMargin
                spacing: 12

                Rectangle {
                    width: 44; height: 44; radius: 12
                    color: "#2c171a"
                    border.color: "#673035"
                    Label { anchors.centerIn: parent; text: "H"; color: "#ff827e"; font.pixelSize: 20; font.bold: true }
                }

                ColumnLayout {
                    spacing: 2
                    Label { text: "Hotel OOP"; color: "#fbf5f2"; font.pixelSize: 17; font.bold: true }
                    Label { text: "Management System"; color: "#beb0b2"; font.pixelSize: 13; visible: !root.veryNarrow }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    visible: !root.veryNarrow
                    radius: 18
                    color: "#1a1517"
                    border.color: "#473638"
                    implicitHeight: 38
                    implicitWidth: yearRow.implicitWidth + 24
                    RowLayout {
                        id: yearRow
                        anchors.centerIn: parent
                        spacing: 8
                        Rectangle { width: 8; height: 8; radius: 4; color: "#ff918a" }
                        Label { text: "Academic Year 2026-2027"; color: "#e3d6d5"; font.pixelSize: 13 }
                    }
                }

                // Separated compact audio control (own container).
                Item { Layout.preferredWidth: 8 }

                Rectangle {
                    width: 44
                    height: 40
                    radius: 10
                    color: "#120f10"
                    border.color: "#3a2327"
                    border.width: 1

                    Rectangle {
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        radius: 9
                        color: coverMuteBtn.pressed ? "#2a171a" : (coverMuteBtn.hovered ? "#231316" : "#1a1518")
                        border.color: root.audioMuted ? "#7a3a40" : "#ff817a"
                        border.width: 1

                        Button {
                            id: coverMuteBtn
                            anchors.fill: parent
                            flat: true
                            hoverEnabled: true
                            Accessible.name: root.audioMuted ? "Unmute background music" : "Mute background music"
                            Accessible.role: Accessible.Button
                            onClicked: root.toggleMuteRequested()
                            ToolTip.visible: hovered
                            ToolTip.delay: 500
                            ToolTip.text: root.audioMuted ? "Unmute music" : "Mute music"
                            background: Rectangle { color: "transparent"; radius: 9 }
                            contentItem: Item {
                                anchors.fill: parent
                                Item {
                                    anchors.centerIn: parent
                                    width: 20
                                    height: 16
                                    Rectangle { x: 1; y: 5; width: 5; height: 6; radius: 1; color: root.audioMuted ? "#c8babc" : "#ff8e87" }
                                    Rectangle { x: 5; y: 3; width: 6; height: 10; radius: 1; color: root.audioMuted ? "#c8babc" : "#ff8e87"; opacity: 0.9 }
                                    Rectangle { visible: !root.audioMuted; x: 13; y: 4; width: 2; height: 8; radius: 1; color: "#ff8e87"; opacity: 0.85 }
                                    Rectangle { visible: !root.audioMuted; x: 17; y: 2; width: 2; height: 12; radius: 1; color: "#ff817a"; opacity: 0.75 }
                                    Rectangle { visible: root.audioMuted; x: 9; y: 0; width: 2; height: 18; radius: 1; color: "#c8babc"; rotation: 35; transformOrigin: Item.Center }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Scrollable content (ensures Enter button is always reachable on small screens)
        Flickable {
            id: contentFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: contentColumn.implicitHeight + (root.pageMargin * 2)
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: contentColumn
                x: root.pageMargin
                y: root.pageMargin
                width: contentFlick.width - (root.pageMargin * 2)
                spacing: 18

                GridLayout {
                    id: mainGrid
                    Layout.fillWidth: true
                    columns: root.narrow ? 1 : 2
                    columnSpacing: 28
                    rowSpacing: 20

                    // Left/content column
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.alignment: Qt.AlignTop
                        spacing: 14

                        Rectangle {
                            Layout.topMargin: 4
                            radius: 16
                            color: "#301b1e"
                            border.color: "#693337"
                            implicitHeight: 34
                            implicitWidth: eyebrowRow.implicitWidth + 24
                            RowLayout {
                                id: eyebrowRow
                                anchors.centerIn: parent
                                spacing: 8
                                Rectangle { width: 6; height: 6; radius: 3; color: "#ff776f" }
                                Label { text: "ACADEMIC PROJECT"; color: "#ff9b94"; font.pixelSize: 11; font.bold: true; font.letterSpacing: 2 }
                            }
                        }

                        Label {
                            text: "Hotel OOP"
                            color: "#fff7f4"
                            font.pixelSize: root.titleSize
                            font.bold: true
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Label {
                            text: "Management System"
                            color: "#ff817a"
                            font.pixelSize: root.titleSize
                            font.bold: true
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Label {
                            text: "An object-oriented approach to hotel management, presented through an immersive visual showcase."
                            color: "#c8babc"
                            font.pixelSize: root.subtitleSize
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                            Layout.maximumWidth: 560
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 8
                            columns: root.veryNarrow ? 1 : 2
                            columnSpacing: 12
                            rowSpacing: 10

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 82
                                radius: 12
                                color: "#1b1618"
                                border.color: "#433035"
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    spacing: 12
                                    Rectangle {
                                        width: 40; height: 40; radius: 10
                                        color: "#301d20"; border.color: "#5a3237"
                                        Label { anchors.centerIn: parent; text: "S"; color: "#ff8e87"; font.bold: true }
                                    }
                                    ColumnLayout {
                                        spacing: 2
                                        Layout.fillWidth: true
                                        Label { text: "Student"; color: "#c8babc"; font.pixelSize: 13 }
                                        Label { text: "MESSOUAKA ABDELHAY"; color: "#fbf5f2"; font.pixelSize: 14; font.bold: true; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 82
                                radius: 12
                                color: "#1b1618"
                                border.color: "#433035"
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    spacing: 12
                                    Rectangle {
                                        width: 40; height: 40; radius: 10
                                        color: "#301d20"; border.color: "#5a3237"
                                        Label { anchors.centerIn: parent; text: "P"; color: "#ff8e87"; font.bold: true }
                                    }
                                    ColumnLayout {
                                        spacing: 2
                                        Layout.fillWidth: true
                                        Label { text: "Supervisor"; color: "#c8babc"; font.pixelSize: 13 }
                                        Label { text: "OKAMI SIFOU"; color: "#fbf5f2"; font.pixelSize: 14; font.bold: true; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: assetsCard.implicitHeight + 28
                            radius: 16
                            color: "#191518"
                            border.color: "#443235"

                            ColumnLayout {
                                id: assetsCard
                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 10

                                RowLayout {
                                    Layout.fillWidth: true
                                    Label { text: "Scene assets"; color: "#fbf5f2"; font.pixelSize: 20; font.bold: true }
                                    Item { Layout.fillWidth: true }
                                    Rectangle {
                                        radius: 12
                                        color: "#1e2823"
                                        border.color: "#3c5146"
                                        implicitHeight: 28
                                        implicitWidth: badgeRow.implicitWidth + 18
                                        RowLayout {
                                            id: badgeRow
                                            anchors.centerIn: parent
                                            spacing: 6
                                            Rectangle { width: 7; height: 7; radius: 3; color: "#9ce2b7" }
                                            Label { text: root.readyCount === 2 ? "Preview ready" : "Loading previews"; color: "#b3ebc9"; font.pixelSize: 12; font.bold: true }
                                        }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: "#362b2d" }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Label { text: "Lobby backdrop"; color: "#fbf5f2"; font.pixelSize: 14; Layout.fillWidth: true }
                                    Label { text: root.lobbyReady ? "Ready" : root.lobbyStatus; color: "#c8babc"; font.pixelSize: 13 }
                                    Rectangle { width: 20; height: 20; radius: 10; color: "#283a31"; Label { anchors.centerIn: parent; text: root.lobbyReady ? "OK" : "..."; color: "#b3ebc9"; font.pixelSize: 9; font.bold: true } }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: "#362b2d" }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Label { text: "Manager character"; color: "#fbf5f2"; font.pixelSize: 14; Layout.fillWidth: true }
                                    Label { text: root.managerReady ? "Ready" : root.managerStatus; color: "#c8babc"; font.pixelSize: 13 }
                                    Rectangle { width: 20; height: 20; radius: 10; color: "#283a31"; Label { anchors.centerIn: parent; text: root.managerReady ? "OK" : "..."; color: "#b3ebc9"; font.pixelSize: 9; font.bold: true } }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.topMargin: 4
                                    height: 4
                                    radius: 2
                                    color: "#2a1a1c"
                                    Rectangle {
                                        height: parent.height
                                        radius: 2
                                        width: parent.width * (root.readyCount / 2.0)
                                        color: "#ff817a"
                                        Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
                                    }
                                }

                                Label { text: root.readyCount + " of 2 previews available"; color: "#c8babc"; font.pixelSize: 13 }
                            }
                        }

                        RowLayout {
                            Layout.topMargin: 8
                            Layout.fillWidth: true
                            spacing: 16
                            Button {
                                id: enterMainButton
                                text: "Enter Main View  ->"
                                onClicked: root.enterRequested()
                                contentItem: Text {
                                    text: parent.text
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#271013"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    implicitWidth: Math.max(190, Math.min(240, enterMainButton.implicitContentWidth + 48))
                                    implicitHeight: 52
                                    radius: 10
                                    color: parent.down ? "#ff6f68" : (parent.hovered ? "#ff9e97" : "#ff817a")
                                    border.color: "#ffaca5"
                                }
                            }
                            Label {
                                text: "Explore the project showcase."
                                color: "#c8babc"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                                visible: !root.veryNarrow
                            }
                        }
                    }

                    // Right/preview column
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredHeight: root.narrow ? Math.max(320, Math.min(460, root.width * 0.62)) : Math.max(420, Math.min(660, contentFlick.height - 20))
                        radius: 22
                        color: "#211612"
                        border.color: "#49342f"
                        clip: true

                        Image {
                            id: previewImage
                            anchors.fill: parent
                            anchors.margins: 2
                            fillMode: Image.PreserveAspectCrop
                            source: root.previewImageUrl
                            visible: status === Image.Ready
                            asynchronous: true
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: !previewImage.visible
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#59352c" }
                                GradientStop { position: 1.0; color: "#211612" }
                            }
                            Label { anchors.centerIn: parent; text: "H"; color: "#edd5cb"; font.pixelSize: 120; font.bold: true; opacity: 0.25 }
                        }

                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#99100a09" }
                                GradientStop { position: 0.28; color: "#00000000" }
                                GradientStop { position: 0.5; color: "#00000000" }
                                GradientStop { position: 1.0; color: "#f50e0a09" }
                            }
                        }

                        Rectangle { anchors.fill: parent; anchors.margins: 12; radius: 15; color: "transparent"; border.color: "#33ffffff" }

                        RowLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 28
                            spacing: 10

                            Rectangle {
                                radius: 16
                                color: "#f2191413"
                                border.color: "#33ffffff"
                                implicitHeight: 34
                                implicitWidth: pillRow.implicitWidth + 20
                                RowLayout {
                                    id: pillRow
                                    anchors.centerIn: parent
                                    spacing: 8
                                    Rectangle { width: 6; height: 6; radius: 3; color: "#ff8e87" }
                                    Label { text: "SCENE PREVIEW"; color: "#fff5ee"; font.pixelSize: 11; font.bold: true; font.letterSpacing: 2 }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                radius: 14
                                color: "#f2191413"
                                border.color: "#33ffffff"
                                implicitHeight: 34
                                implicitWidth: 72
                                Label { anchors.centerIn: parent; text: "01 / 02"; color: "#fff5ee"; font.pixelSize: 12; font.family: "Consolas" }
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 28
                            spacing: 8

                            Rectangle { Layout.fillWidth: true; height: 1; color: "#40ffffff" }
                            Label { text: "ENVIRONMENT / 01"; color: "#ffaaa0"; font.pixelSize: 12; font.family: "Consolas"; font.letterSpacing: 2 }
                            Label { text: "The Hotel Lobby"; color: "#fff5ee"; font.pixelSize: Math.max(24, Math.min(34, root.width * 0.03)); font.bold: true; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            Label { text: "A warm welcome, after hours."; color: "#e3d3cb"; font.pixelSize: 14 }
                        }
                    }
                }
            }
        }

        // Footer
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            color: "transparent"

            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.leftMargin: root.pageMargin; anchors.rightMargin: root.pageMargin; height: 1; color: "#36292b" }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.pageMargin
                anchors.rightMargin: root.pageMargin
                Label { text: "Hotel OOP Management System"; color: "#bcafb1"; font.pixelSize: 13; elide: Text.ElideRight; Layout.fillWidth: true }
                Label { text: "Academic Project . 2026-2027"; color: "#bcafb1"; font.pixelSize: 13 }
            }
        }
    }

    // Block pass-through clicks behind cover content.
    MouseArea {
        anchors.fill: parent
        z: -1
        acceptedButtons: Qt.AllButtons
        hoverEnabled: false
        onPressed: function(mouse) { mouse.accepted = true }
        onReleased: function(mouse) { mouse.accepted = true }
        onClicked: function(mouse) { mouse.accepted = true }
        onWheel: function(wheel) { wheel.accepted = true }
    }
}