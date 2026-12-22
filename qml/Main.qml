import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick3D
import QtMultimedia

/* ============================================================
 * Main.qml
 * - Shows UI immediately (no splash delay)
 * - Surfaces exact RuntimeLoader status/error diagnostics for 3D assets
 * - Hotel OOP UI (popups) connected to C++ HotelBridge
 * ============================================================ */
ApplicationWindow {
    id: window
    width: 1440
    height: 900
    visible: true
    title: "Hotel OOP Management System - 3D"
    color: "#0b0b0d"

    palette.window: "#0b0b0d"
    palette.windowText: "#ffffff"
    palette.base: "#141418"
    palette.alternateBase: "#1a1a1f"
    palette.text: "#ffffff"
    palette.button: "#5a1a1f"
    palette.buttonText: "#ffffff"
    palette.highlight: "#dc2626"
    palette.highlightedText: "#f5f5f5"
    palette.mid: "#3a1518"
    palette.dark: "#0b0b0d"
    palette.light: "#4a151b"
    palette.placeholderText: "#a3a3a3"

    readonly property string lobbyModelUrl: (typeof lobbyAppUrl !== "undefined" && lobbyAppUrl.length > 0) ? lobbyAppUrl : (appDir + "/3d_modula/restaurant_in_the_evening.glb")
    readonly property string managerModelUrl: (typeof managerAppUrl !== "undefined" && managerAppUrl.length > 0) ? managerAppUrl : (appDir + "/3d_modula/man.glb")
    readonly property string lobbyModelSourceFallback: (typeof lobbySourceUrl !== "undefined" && lobbySourceUrl.length > 0) ? lobbySourceUrl : (sourceDir + "/3d_modula/restaurant_in_the_evening.glb")
    readonly property string managerModelSourceFallback: (typeof managerSourceUrl !== "undefined" && managerSourceUrl.length > 0) ? managerSourceUrl : (sourceDir + "/3d_modula/man.glb")

    property string statusText: "Diagnosing 3D asset loading..."
    property bool statusIsError: false
    property bool lobbyLoaded: modelLoader.item ? modelLoader.item.lobbyLoaded : false
    property bool managerLoaded: modelLoader.item ? modelLoader.item.managerLoaded : false

    readonly property string lobbyStatus: modelLoader.item ? modelLoader.item.lobbyStatusText : "SceneNotLoaded"
    readonly property string managerStatus: modelLoader.item ? modelLoader.item.managerStatusText : "SceneNotLoaded"
    readonly property string lobbyError: modelLoader.item ? modelLoader.item.lobbyErrorText : ""
    readonly property string managerError: modelLoader.item ? modelLoader.item.managerErrorText : ""
    readonly property string lobbyActiveUrl: modelLoader.item ? modelLoader.item.lobbyActiveUrl : ""
    readonly property string managerActiveUrl: modelLoader.item ? modelLoader.item.managerActiveUrl : ""

    property string consoleLogText: ""
    // Single toggle for dev tools (camera controls + diagnostics console). Hidden by default.
    property bool debugToolsVisible: false
    // Camera is fixed to the exact requested startup pose.
    property bool cameraLocked: true
    property bool mainEntered: false
    property bool showMainView: false
    property bool audioMuted: false
    property string audioStatus: "Loading"
    property int selectedScene: 0 // 0 lobby, 1 manager

    readonly property string resolvedAudioUrl: {
        if (typeof audioAppExists !== "undefined" && audioAppExists)
            return String(audioAppUrl)
        if (typeof audioSourceExists !== "undefined" && audioSourceExists)
            return String(audioSourceUrl)
        return ""
    }
    readonly property string resolvedPreviewUrl: {
        if (typeof previewAppExists !== "undefined" && previewAppExists)
            return String(previewAppUrl)
        if (typeof previewSourceExists !== "undefined" && previewSourceExists)
            return String(previewSourceUrl)
        return ""
    }

    function enterMainUi(reason) {
        if (mainEntered)
            return
        mainEntered = true
        if (loadingOverlay) {
            loadingOverlay.stop()
            loadingOverlay.opacity = 0
            loadingOverlay.visible = false
        }
        console.log("[Loading] entered main UI (" + reason + ")")
    }

    function enterShowcase() {
        showMainView = true
        enterMainUi("enter_main_view")
        if (bgMusic.playbackState !== MediaPlayer.PlayingState) {
            audioAutoplayTimer.restart()
        }
        console.log("[UI] Enter Main View")
    }


    function toggleAudioMute() {
        audioMuted = !audioMuted
        bgAudioOutput.muted = audioMuted
        if (!audioMuted && bgMusic.playbackState !== MediaPlayer.PlayingState) {
            bgMusic.play()
        }
        console.log("[Audio] muted=", audioMuted)
    }

    MediaPlayer {
        id: bgMusic
        source: window.resolvedAudioUrl
        audioOutput: AudioOutput {
            id: bgAudioOutput
            volume: 0.45
            muted: window.audioMuted
        }
        loops: MediaPlayer.Infinite
        onPlaybackStateChanged: {
            window.audioStatus = playbackState === MediaPlayer.PlayingState ? "Playing" : (playbackState === MediaPlayer.PausedState ? "Paused" : "Stopped")
            console.log("[Audio] playbackState=", window.audioStatus)
        }
        onErrorOccurred: function(error, errorString) {
            window.audioStatus = "Error"
            console.warn("[Audio] error:", error, errorString)
        }
    }

    Timer {
        id: audioAutoplayTimer
        interval: 300
        repeat: false
        running: false
        onTriggered: {
            if (window.resolvedAudioUrl.length === 0) {
                window.audioStatus = "Missing file"
                console.warn("[Audio] WAV file not found.")
                return
            }
            console.log("[Audio] attempting autoplay:", window.resolvedAudioUrl)
            bgMusic.play()
        }
    }
    function logLine(msg) {
        var line = "[" + Qt.formatTime(new Date(), "hh:mm:ss") + "] " + msg
        console.log(line)
        consoleLogText = consoleLogText + line + "\n"
    }

    readonly property string diagnosticsText:
        "LOBBY [" + lobbyStatus + "] exists(app/src)=" + String(typeof lobbyAppExists !== "undefined" ? lobbyAppExists : "n/a")
        + "/" + String(typeof lobbySourceExists !== "undefined" ? lobbySourceExists : "n/a")
        + " url=" + lobbyActiveUrl
        + " error=" + (lobbyError.length > 0 ? lobbyError : "(none)")
        + " | MANAGER [" + managerStatus + "] exists(app/src)=" + String(typeof managerAppExists !== "undefined" ? managerAppExists : "n/a")
        + "/" + String(typeof managerSourceExists !== "undefined" ? managerSourceExists : "n/a")
        + " url=" + managerActiveUrl
        + " error=" + (managerError.length > 0 ? managerError : "(none)")

    property bool notificationVisible: false
    property string notificationType: "info"   // success | error | info
    property string notificationTitle: ""
    property string notificationMessage: ""
    property int notificationAutoDismissMs: 3500

    function showNotification(type, title, message, autoDismissMs) {
        notificationType = type
        notificationTitle = title
        notificationMessage = message
        notificationAutoDismissMs = autoDismissMs
        notificationVisible = true
        notificationDismissTimer.stop()
        if (autoDismissMs > 0) {
            notificationDismissTimer.interval = autoDismissMs
            notificationDismissTimer.restart()
        }
    }

    function dismissNotification() {
        notificationDismissTimer.stop()
        notificationVisible = false
    }
    function showStatus(message, isError) {
        statusText = message
        statusIsError = isError
        statusBar.visible = true
        statusHideTimer.restart()
    }

    function refreshReservationsView() {
        reservationsPopup.modelData = hotelBridge.reservations()
    }


    Connections {
        target: hotelBridge
        function onInfoOccurred(message) {
            showStatus(message, false)
            var lower = String(message).toLowerCase()
            var isSuccess = lower.indexOf("swap") !== -1
                            || lower.indexOf("updated") !== -1
                            || lower.indexOf("cancel") !== -1
                            || lower.indexOf("deleted") !== -1
                            || lower.indexOf("created") !== -1
                            || lower.indexOf("confirmed") !== -1
            showNotification(isSuccess ? "success" : "info", isSuccess ? "Success" : "Information", String(message), 3500)
        }
        function onErrorOccurred(message) {
            showStatus(message, true)
            showNotification("error", "Action Failed", String(message), 0)
        }
        function onReservationCreated(reservationId) {
            refreshReservationsView()
            var summary = "Reservation #" + reservationId + " was created successfully."
            summary += "\nThe room has been assigned and the reservation is now active."
            showNotification("success", "Reservation Confirmed", summary, 4000)
        }
        function onVipTierSelected(active) { if (active) managerController.playVip() }
        function onManagerAnimationTriggered(animationName) {
            if (animationName === "greeting") managerController.playGreeting()
            else if (animationName === "vip") managerController.playVip()
        }
        function onDataChanged() {
            if (reservationsPopup.visible) refreshReservationsView()
            if (floorPopup.visible) floorPopup.refresh()
            if (statsPopup.visible) statsPopup.refresh()
        }
    }
    Timer {
        id: statusHideTimer
        interval: 4500
        repeat: false
        onTriggered: {
            if (window.lobbyLoaded && window.managerLoaded)
                statusBar.visible = false
        }
    }

    /* ============================================================
     * 3D scene (always visible, with fallback geometry)
     * ============================================================ */
    View3D {
        id: view3d
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.bottom: diagnosticsPanel.top
        camera: mainCamera
        environment: sceneEnv

        SceneEnvironment {
            id: sceneEnv
            clearColor: "#0b0b0d"
            backgroundMode: SceneEnvironment.Color
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
        }

        PerspectiveCamera {
            id: mainCamera
            position: Qt.vector3d(0, 180, 650)
            eulerRotation: Qt.vector3d(-8, 0, 0)
            clipNear: 1
            clipFar: 50000
            fieldOfView: 60

            property real moveSpeed: 8
            property real fastMultiplier: 4

            function moveLocal(dx, dy, dz) {
                if (window.cameraLocked)
                    return
                // Move relative to camera yaw (Y) and pitch (X)
                var yaw = eulerRotation.y * Math.PI / 180.0
                var pitch = eulerRotation.x * Math.PI / 180.0
                var cy = Math.cos(yaw)
                var sy = Math.sin(yaw)
                var cp = Math.cos(pitch)
                var sp = Math.sin(pitch)

                // Forward vector (camera looks toward -Z in local space when rotation is 0)
                var fx = -sy * cp
                var fy = sp
                var fz = -cy * cp
                // Right vector
                var rx = cy
                var ry = 0
                var rz = -sy
                // Up vector (world up for easier control)
                var ux = 0
                var uy = 1
                var uz = 0

                position.x += fx * dz + rx * dx + ux * dy
                position.y += fy * dz + ry * dx + uy * dy
                position.z += fz * dz + rz * dx + uz * dy
            }
        }

        DirectionalLight {
            eulerRotation.x: -40
            eulerRotation.y: 30
            brightness: 2.0
            castsShadow: true
            shadowFactor: 60
        }
        DirectionalLight {
            eulerRotation.x: -15
            eulerRotation.y: -140
            brightness: 0.9
        }
        PointLight {
            position: Qt.vector3d(0, 220, 120)
            brightness: hotelBridge.vipActive ? 350 : 80
            color: hotelBridge.vipActive ? "#f87171" : "#d4caca"
        }

        Node {
            id: sceneRoot

            Node {
                id: fallbackBackdrop
                visible: !window.lobbyLoaded
                Model {
                    source: "#Rectangle"
                    eulerRotation.x: -90
                    scale: Qt.vector3d(30, 30, 1)
                    position: Qt.vector3d(0, -1, 0)
                    materials: PrincipledMaterial { baseColor: "#1a1a1d"; roughness: 0.9 }
                }
                Model {
                    source: "#Cube"
                    position: Qt.vector3d(0, 120, -260)
                    scale: Qt.vector3d(8.5, 2.8, 0.1)
                    materials: PrincipledMaterial { baseColor: "#141418"; roughness: 0.95 }
                }
                Model {
                    source: "#Cube"
                    position: Qt.vector3d(0, 28, -70)
                    scale: Qt.vector3d(2.8, 0.6, 0.9)
                    materials: PrincipledMaterial { baseColor: "#3a1518"; roughness: 0.5 }
                }
            }

            Node {
                id: managerRoot
                position: Qt.vector3d(0, 0, 40)
                Node {
                    id: fallbackManager
                    visible: !window.managerLoaded
                    Model {
                        source: "#Cylinder"
                        position: Qt.vector3d(0, 75, 0)
                        scale: Qt.vector3d(0.45, 1.2, 0.35)
                        materials: PrincipledMaterial { baseColor: "#1a1a1f"; roughness: 0.6; metalness: 0.1 }
                    }
                    Model {
                        source: "#Sphere"
                        position: Qt.vector3d(0, 155, 0)
                        scale: Qt.vector3d(0.28, 0.32, 0.28)
                        materials: PrincipledMaterial { baseColor: "#d4c4b0"; roughness: 0.7 }
                    }
                    Model {
                        source: "#Cube"
                        position: Qt.vector3d(0, 108, 18)
                        scale: Qt.vector3d(0.06, 0.35, 0.02)
                        materials: PrincipledMaterial { baseColor: hotelBridge.vipActive ? "#dc2626" : "#4a151b"; roughness: 0.4 }
                    }
                }
            }

            Loader3D {
                id: modelLoader
                active: true
                source: "HotelScene.qml"
                onStatusChanged: {
                    window.logLine("Loader3D HotelScene.qml status=" + status + " (0=Null,1=Ready,2=Loading,3=Error)")
                    if (status === Loader3D.Error) {
                        window.logLine("Loader3D ERROR: HotelScene.qml failed to load (check Application Output for import/parse error).")
                        window.logLine("HINT: HotelScene.qml likely failed due to missing QtQuick3D.Helpers/RuntimeLoader import.")
                    }
                    if (status === Loader3D.Ready) {
                        window.logLine("HotelScene.qml loaded successfully. Inner GLB loader will report separately.")
                    }
                }
            }
        }
    }

    Item {
        id: camController
        anchors.fill: view3d
        z: 5
        focus: true

        property bool wDown: false
        property bool aDown: false
        property bool sDown: false
        property bool dDown: false
        property bool qDown: false
        property bool eDown: false
        property bool shiftDown: false

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_W || event.key === Qt.Key_Up) wDown = true
            else if (event.key === Qt.Key_S || event.key === Qt.Key_Down) sDown = true
            else if (event.key === Qt.Key_A || event.key === Qt.Key_Left) aDown = true
            else if (event.key === Qt.Key_D || event.key === Qt.Key_Right) dDown = true
            else if (event.key === Qt.Key_Q) qDown = true
            else if (event.key === Qt.Key_E) eDown = true
            else if (event.key === Qt.Key_Shift) shiftDown = true
            else { event.accepted = false; return }
            event.accepted = true
        }
        Keys.onReleased: (event) => {
            if (event.key === Qt.Key_W || event.key === Qt.Key_Up) wDown = false
            else if (event.key === Qt.Key_S || event.key === Qt.Key_Down) sDown = false
            else if (event.key === Qt.Key_A || event.key === Qt.Key_Left) aDown = false
            else if (event.key === Qt.Key_D || event.key === Qt.Key_Right) dDown = false
            else if (event.key === Qt.Key_Q) qDown = false
            else if (event.key === Qt.Key_E) eDown = false
            else if (event.key === Qt.Key_Shift) shiftDown = false
            else { event.accepted = false; return }
            event.accepted = true
        }

        Timer {
            interval: 16
            running: true
            repeat: true
            onTriggered: {
                var speed = mainCamera.moveSpeed * (camController.shiftDown ? mainCamera.fastMultiplier : 1.0)
                var dx = 0; var dy = 0; var dz = 0
                if (camController.aDown) dx -= speed
                if (camController.dDown) dx += speed
                if (camController.eDown) dy += speed
                if (camController.qDown) dy -= speed
                if (camController.wDown) dz += speed
                if (camController.sDown) dz -= speed
                if (dx !== 0 || dy !== 0 || dz !== 0)
                    mainCamera.moveLocal(dx, dy, dz)
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            property real lastX: 0
            property real lastY: 0
            onPressed: (mouse) => {
                camController.forceActiveFocus()
                lastX = mouse.x
                lastY = mouse.y
            }
            onPositionChanged: (mouse) => {
                if (!pressed) return
                var dx = mouse.x - lastX
                var dy = mouse.y - lastY
                if (mouse.buttons & Qt.LeftButton) {
                    // Look around (free camera)
                    mainCamera.eulerRotation.y -= dx * 0.25
                    mainCamera.eulerRotation.x = Math.max(-89, Math.min(89, mainCamera.eulerRotation.x - dy * 0.25))
                } else if (mouse.buttons & Qt.MiddleButton) {
                    // Pan
                    mainCamera.moveLocal(-dx * 0.8, dy * 0.8, 0)
                } else if (mouse.buttons & Qt.RightButton) {
                    // Fast pan / strafe+up
                    mainCamera.moveLocal(-dx * 1.2, dy * 1.2, 0)
                }
                lastX = mouse.x
                lastY = mouse.y
            }
            onWheel: (wheel) => {
                camController.forceActiveFocus()
                var step = wheel.angleDelta.y > 0 ? mainCamera.moveSpeed * 3 : -mainCamera.moveSpeed * 3
                mainCamera.moveLocal(0, 0, step)
            }
        }
    }

    QtObject {
        id: managerController
        function playGreeting() {
            greetingAnim.restart()
            if (modelLoader.item && modelLoader.item.playGreeting)
                modelLoader.item.playGreeting()
        }
        function playVip() {
            vipPulseAnim.restart()
            if (modelLoader.item && modelLoader.item.playVip)
                modelLoader.item.playVip()
        }
    }

    SequentialAnimation {
        id: greetingAnim
        running: false
        NumberAnimation { target: managerRoot; property: "eulerRotation.y"; to: 20; duration: 260; easing.type: Easing.InOutQuad }
        NumberAnimation { target: managerRoot; property: "eulerRotation.y"; to: -20; duration: 340; easing.type: Easing.InOutQuad }
        NumberAnimation { target: managerRoot; property: "eulerRotation.y"; to: 0; duration: 260; easing.type: Easing.InOutQuad }
    }
    SequentialAnimation {
        id: idleAnim
        running: true
        loops: Animation.Infinite
        NumberAnimation { target: managerRoot; property: "y"; to: 4; duration: 1400; easing.type: Easing.InOutSine }
        NumberAnimation { target: managerRoot; property: "y"; to: 0; duration: 1400; easing.type: Easing.InOutSine }
    }
    SequentialAnimation {
        id: vipPulseAnim
        running: false
        ParallelAnimation {
            NumberAnimation { target: managerRoot; property: "scale.x"; to: 1.08; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: managerRoot; property: "scale.y"; to: 1.08; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: managerRoot; property: "scale.z"; to: 1.08; duration: 180; easing.type: Easing.OutQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: managerRoot; property: "scale.x"; to: 1.0; duration: 220; easing.type: Easing.InOutQuad }
            NumberAnimation { target: managerRoot; property: "scale.y"; to: 1.0; duration: 220; easing.type: Easing.InOutQuad }
            NumberAnimation { target: managerRoot; property: "scale.z"; to: 1.0; duration: 220; easing.type: Easing.InOutQuad }
        }
    }

    /* Top action bar */
    Rectangle {
        id: topBar
        enabled: window.showMainView
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 72
        color: "#f20b0b0d"
        border.color: "#3a1518"
        z: 20
        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
            ColumnLayout {
                spacing: 2
                Label { text: "Hotel OOP Management System"; color: "#f5f5f5"; font.pixelSize: 22; font.bold: true }
                Label {
                    text: "3D: lobby=" + lobbyStatus + " | manager=" + managerStatus
                    color: (window.lobbyLoaded && window.managerLoaded) ? "#8fd7b5" : "#f0c36a"
                    font.pixelSize: 12
                }
            }
            Item { Layout.fillWidth: true }

            Button {
                text: "New Reservation"
                contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { implicitWidth: 130; implicitHeight: 36; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                onClicked: { guestPopup.reset(); guestPopup.open(); hotelBridge.triggerGreeting() }
            }
            Button {
                text: "Reservations"
                contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { implicitWidth: 110; implicitHeight: 36; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                onClicked: { refreshReservationsView(); reservationsPopup.open() }
            }
            Button {
                text: "Statistics"
                contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { implicitWidth: 96; implicitHeight: 36; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                onClicked: { statsPopup.refresh(); statsPopup.open() }
            }
            Button {
                text: "Floor Filter"
                contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                background: Rectangle { implicitWidth: 100; implicitHeight: 36; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                onClicked: { floorPopup.refresh(); floorPopup.open() }
            }

            // Separated audio control (not part of hotel management actions).
            Item { Layout.preferredWidth: 10 }

            Rectangle {
                id: audioControlContainer
                Layout.preferredWidth: 52
                Layout.preferredHeight: 44
                radius: 10
                color: "#120f10"
                border.color: "#3a2327"
                border.width: 1

                Rectangle {
                    anchors.centerIn: parent
                    width: 38
                    height: 38
                    radius: 10
                    color: muteIconButton.pressed ? "#2a171a" : (muteIconButton.hovered ? "#231316" : "#1a1518")
                    border.color: window.audioMuted ? "#7a3a40" : "#ff817a"
                    border.width: 1

                    Button {
                        id: muteIconButton
                        anchors.fill: parent
                        flat: true
                        hoverEnabled: true
                        Accessible.name: window.audioMuted ? "Unmute background music" : "Mute background music"
                        Accessible.role: Accessible.Button
                        onClicked: window.toggleAudioMute()
                        ToolTip.visible: hovered
                        ToolTip.delay: 500
                        ToolTip.text: window.audioMuted ? "Unmute music" : "Mute music"

                        background: Rectangle { color: "transparent"; radius: 10 }

                        contentItem: Item {
                            anchors.fill: parent

                            // Speaker icon (simple vector shapes)
                            Item {
                                anchors.centerIn: parent
                                width: 20
                                height: 16

                                // speaker body
                                Rectangle {
                                    x: 1; y: 5
                                    width: 5; height: 6
                                    radius: 1
                                    color: window.audioMuted ? "#c8babc" : "#ff8e87"
                                }
                                // speaker cone
                                Rectangle {
                                    x: 5; y: 3
                                    width: 6; height: 10
                                    radius: 1
                                    color: window.audioMuted ? "#c8babc" : "#ff8e87"
                                    opacity: 0.9
                                }
                                // sound waves (active)
                                Rectangle {
                                    visible: !window.audioMuted
                                    x: 13; y: 4
                                    width: 2; height: 8
                                    radius: 1
                                    color: "#ff8e87"
                                    opacity: 0.85
                                }
                                Rectangle {
                                    visible: !window.audioMuted
                                    x: 17; y: 2
                                    width: 2; height: 12
                                    radius: 1
                                    color: "#ff817a"
                                    opacity: 0.75
                                }
                                // muted slash
                                Rectangle {
                                    visible: window.audioMuted
                                    x: 9
                                    y: 0
                                    width: 2
                                    height: 18
                                    radius: 1
                                    color: "#c8babc"
                                    rotation: 35
                                    transformOrigin: Item.Center
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    /* Diagnostics + on-screen console panel. */
    Rectangle {
        id: diagnosticsPanel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: statusBar.top
        height: window.debugToolsVisible ? 260 : 0
        visible: window.debugToolsVisible
        color: "#f2141418"
        border.color: "#4a151b"
        z: 20

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Diagnostics Console (Left-drag look, Right/Middle drag pan, Wheel/WASD move, Q/E up-down, Shift fast)"; color: "#f87171"; font.bold: true; font.pixelSize: 12 }
                Item { Layout.fillWidth: true }
                Button {
                    text: "Copy/Clear Log"
                    onClicked: window.consoleLogText = ""
                }
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: "#d4b0b0"
                font.pixelSize: 11
                text: diagnosticsText
            }

            Label {
                Layout.fillWidth: true
                color: "#fca5a5"
                font.pixelSize: 11
                text: "LIVE  X=" + mainCamera.position.x.toFixed(2)
                      + "  Y=" + mainCamera.position.y.toFixed(2)
                      + "  Z=" + mainCamera.position.z.toFixed(2)
                      + "  RotX=" + mainCamera.eulerRotation.x.toFixed(2)
                      + "  RotY=" + mainCamera.eulerRotation.y.toFixed(2)
                      + "  FOV=" + mainCamera.fieldOfView.toFixed(1)

            }

            RowLayout {
                Layout.fillWidth: true
                visible: window.debugToolsVisible
                spacing: 4
                Label { text: "X"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camX; from: -100000; to: 100000; stepSize: 1; value: Math.round(mainCamera.position.x); editable: true; enabled: !window.cameraLocked; onValueModified: mainCamera.position.x = value }
                Label { text: "Y"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camY; from: -100000; to: 100000; stepSize: 1; value: Math.round(mainCamera.position.y); editable: true; enabled: !window.cameraLocked; onValueModified: mainCamera.position.y = value }
                Label { text: "Z"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camZ; from: -100000; to: 100000; stepSize: 1; value: Math.round(mainCamera.position.z); editable: true; enabled: !window.cameraLocked; onValueModified: mainCamera.position.z = value }
                Label { text: "RX"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camRX; from: -180; to: 180; stepSize: 1; value: Math.round(mainCamera.eulerRotation.x); editable: true; onValueModified: mainCamera.eulerRotation.x = value }
                Label { text: "RY"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camRY; from: -3600; to: 3600; stepSize: 1; value: Math.round(mainCamera.eulerRotation.y); editable: true; onValueModified: mainCamera.eulerRotation.y = value }
                Label { text: "FOV"; color: "#d4caca"; font.pixelSize: 10 }
                SpinBox { id: camFov; from: 1; to: 179; stepSize: 1; value: Math.round(mainCamera.fieldOfView); editable: true; onValueModified: mainCamera.fieldOfView = value }
                Button { text: "Reset Cam"; onClicked: { mainCamera.position = Qt.vector3d(348.87, -15.48, -941.71); mainCamera.eulerRotation = Qt.vector3d(3.80, -5.40, 0); mainCamera.fieldOfView = 60; sceneRoot.eulerRotation = Qt.vector3d(0,0,0); window.cameraLocked = true; showStatus("Reset to default camera.", false) } }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#0b0b0d"
                border.color: "#3a1518"
                radius: 4

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 6
                    TextArea {
                        id: consoleArea
                        readOnly: true
                        wrapMode: TextArea.Wrap
                        selectByMouse: true
                        color: "#f5f5f5"
                        background: null
                        font.pixelSize: 11
                        text: window.consoleLogText
                    }
                }
            }
        }
    }

    Rectangle {
        id: statusBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 34
        color: statusIsError ? "#cc7f1d1d" : "#cc2a1215"
        visible: true
        z: 20
        Label {
            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
            verticalAlignment: Text.AlignVCenter
            text: statusText
            color: "#f5f5f5"
            elide: Text.ElideRight
        }
    }

    /* Dim overlay for popups */
    Rectangle {
        id: dimOverlay
        anchors.fill: parent
        z: 30
        color: "#000000"
        opacity: (guestPopup.opened || tierPopup.opened || reservationsPopup.opened || searchPopup.opened
                  || modifyPopup.opened || deletePopup.opened || swapPopup.opened || statsPopup.opened || floorPopup.opened) ? 0.45 : 0.0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 160 } }
        MouseArea { anchors.fill: parent; enabled: dimOverlay.visible }
    }

    /* Guest & stay intake */
    Popup {
        id: guestPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 560; padding: 20; z: 40
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        function reset() { firstNameField.text = ""; lastNameField.text = ""; phoneField.text = ""; capacityBox.currentIndex = 0; nightsBox.value = 1 }
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Guest & Stay Intake"; font.pixelSize: 22; font.bold: true; color: "#f5f5f5" }
            GridLayout {
                columns: 2; columnSpacing: 10; rowSpacing: 8; Layout.fillWidth: true
                Label { text: "First name:"; color: "#f5f5f5" }
                TextField { id: firstNameField; Layout.fillWidth: true; placeholderText: "e.g. Ahmed" }
                Label { text: "Last name:"; color: "#f5f5f5" }
                TextField { id: lastNameField; Layout.fillWidth: true; placeholderText: "e.g. Ali" }
                Label { text: "Phone:"; color: "#f5f5f5" }
                TextField { id: phoneField; Layout.fillWidth: true; placeholderText: "At least 7 characters" }
                Label { text: "Capacity:"; color: "#f5f5f5" }
                ComboBox {
                    id: capacityBox; Layout.fillWidth: true; textRole: "label"; valueRole: "value"
                    model: [{ label: "1 (Single)", value: 1 }, { label: "2 (Double)", value: 2 }, { label: "4 (Quad)", value: 4 }]
                }
                Label { text: "Nights:"; color: "#f5f5f5" }
                SpinBox { id: nightsBox; from: 1; to: 365; value: 1; editable: true; Layout.fillWidth: true }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Cancel"; onClicked: guestPopup.close() }
                Button {
                    text: "Next: Tier"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 110; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: {
                        if (firstNameField.text.trim().length === 0 || lastNameField.text.trim().length === 0) { showStatus("First and last name are required.", true); return }
                        if (phoneField.text.trim().length < 7) { showStatus("Phone number must have at least 7 characters.", true); return }
                        guestPopup.close(); tierPopup.selectedTier = 1; tierPopup.open()
                    }
                }
            }
        }
    }

    /* Tier selection */
    Popup {
        id: tierPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 640; padding: 20; z: 40
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        property int selectedTier: 1
        ColumnLayout {
            anchors.fill: parent; spacing: 12
            Label { text: "Select Membership Tier"; font.pixelSize: 22; font.bold: true; color: "#f5f5f5" }
            Label { text: "MembershipCard is composition (never inherited from Guest)."; color: "#b0a8a8"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            ButtonGroup { id: tierGroup }
            Repeater {
                model: [
                    { tier: 1, name: "Silver / Comfort", discount: "5% off", perks: "Lounge access, basic support" },
                    { tier: 2, name: "Gold / Club", discount: "15% off", perks: "Pool, gym, standard breakfast" },
                    { tier: 3, name: "VIP / Royal", discount: "25% off", perks: "All facilities, flexible check-in/out, top priority" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true; Layout.preferredHeight: 56; radius: 8
                    color: tierPopup.selectedTier === modelData.tier ? "#2a1215" : "#1a1a1f"
                    border.color: tierPopup.selectedTier === modelData.tier ? "#dc2626" : "#3a1518"
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 10; spacing: 10
                        RadioButton {
                            checked: tierPopup.selectedTier === modelData.tier
                            ButtonGroup.group: tierGroup
                            text: modelData.name
                            onToggled: { if (checked) { tierPopup.selectedTier = modelData.tier; hotelBridge.selectTier(modelData.tier) } }
                        }
                        Label { text: "(" + modelData.discount + ")"; color: "#f87171"; font.bold: true }
                        Label { text: "- " + modelData.perks; color: "#b0a8a8"; Layout.fillWidth: true; elide: Text.ElideRight }
                    }
                    MouseArea { anchors.fill: parent; onClicked: { tierPopup.selectedTier = modelData.tier; hotelBridge.selectTier(modelData.tier) } }
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Back"; onClicked: { tierPopup.close(); guestPopup.open() } }
                Button {
                    text: "Confirm Reservation"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 160; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: {
                        const ok = hotelBridge.createReservation(firstNameField.text, lastNameField.text, phoneField.text,
                                                                 capacityBox.currentValue, nightsBox.value, tierPopup.selectedTier)
                        if (ok) { tierPopup.close(); guestPopup.reset(); refreshReservationsView() }
                    }
                }
            }
        }
    }

    /* Reservations list */
    Popup {
        id: reservationsPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 1040; height: 640; padding: 16; z: 40
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        property var modelData: []
        onOpened: refreshReservationsView()
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Label { text: "Reservations"; font.pixelSize: 22; font.bold: true; color: "#f5f5f5" }
                Item { Layout.fillWidth: true }
                Button { text: "Search"; onClicked: searchPopup.open() }
                Button { text: "Modify"; onClicked: modifyPopup.open() }
                Button { text: "Delete"; onClicked: deletePopup.open() }
                Button { text: "Swap Rooms"; onClicked: swapPopup.open() }
                Button { text: "Refresh"; onClicked: refreshReservationsView() }
                Button { text: "Close"; onClicked: reservationsPopup.close() }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; color: "#f5f5f5"; border.color: "#d7dde6"; radius: 6
                ListView {
                    anchors.fill: parent; anchors.margins: 8; clip: true; spacing: 6; model: reservationsPopup.modelData
                    delegate: Rectangle {
                        required property var modelData
                        width: ListView.view.width; height: 88; radius: 6
                        color: String(modelData.tier).indexOf("VIP") === 0 ? "#2a1414" : "#1a1a1f"
                        border.color: String(modelData.tier).indexOf("VIP") === 0 ? "#b91c1c" : "#3a1518"
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 10; spacing: 12
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 2
                                Label { text: "#" + modelData.id + "  -  " + modelData.guestName; font.bold: true; color: "#f5f5f5" }
                                Label { text: "Phone: " + modelData.phone + " | Room " + modelData.roomNumber + " (" + modelData.roomType + ", cap " + modelData.capacity + ", floor " + modelData.floor + ")"; color: "#b0a8a8"; elide: Text.ElideRight; Layout.fillWidth: true }
                                Label { text: "Nights: " + modelData.nights + " | " + modelData.tier + " (" + modelData.discountPercent + "% off)"; color: "#b0a8a8"; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            Label { text: "$" + Number(modelData.total).toFixed(2); font.pixelSize: 18; font.bold: true; color: "#f87171" }
                        }
                    }
                    Label { anchors.centerIn: parent; visible: parent.count === 0; text: "No active reservations."; color: "#a3a3a3" }
                }
            }
        }
    }

    /* Search */
    Popup {
        id: searchPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 700; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        property string resultText: "Enter an ID or guest name, then press Search."
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Search Reservation"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                TextField { id: searchIdField; Layout.preferredWidth: 180; placeholderText: "Reservation ID" }
                Button {
                    text: "Search by ID"
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 110; implicitHeight: 40; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                    onClicked: {
                        const id = parseInt(searchIdField.text)
                        if (isNaN(id)) { searchPopup.resultText = "Please enter a valid numeric reservation ID."; return }
                        const res = hotelBridge.searchReservation(id)
                        if (!res || !res.id) { searchPopup.resultText = "Reservation not found."; return }
                        searchPopup.resultText = "#" + res.id + " " + res.guestName + "\nPhone: " + res.phone + "\nRoom: " + res.roomNumber + " (" + res.roomType + ", cap " + res.capacity + ", floor " + res.floor + ")\nNights: " + res.nights + "\nTier: " + res.tier + " (" + res.discountPercent + "% off)\nTotal: $" + Number(res.total).toFixed(2)
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                TextField { id: searchNameField; Layout.fillWidth: true; placeholderText: "Guest name (partial match)" }
                Button {
                    text: "Search by Name"
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 120; implicitHeight: 40; radius: 6; color: parent.down ? "#5a1a1f" : (parent.hovered ? "#6b2025" : "#3a1518"); border.color: "#7f1d1d" }
                    onClicked: {
                        const name = searchNameField.text.trim()
                        if (name.length === 0) { searchPopup.resultText = "Enter a name to search."; return }
                        const results = hotelBridge.searchReservationsByName(name)
                        if (!results || results.length === 0) { searchPopup.resultText = "No matching reservations."; return }
                        let out = ""; for (let i = 0; i < results.length; ++i) { const r = results[i]; out += "#" + r.id + " " + r.guestName + " | Room " + r.roomNumber + " | " + r.tier + " | $" + Number(r.total).toFixed(2) + "\n" }
                        searchPopup.resultText = out.trim()
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.preferredHeight: 180; color: "#f5f5f5"; radius: 6; border.color: "#d7dde6"
                ScrollView { anchors.fill: parent; anchors.margins: 8; TextArea { text: searchPopup.resultText; readOnly: true; wrapMode: TextArea.Wrap; color: "#f5f5f5"; background: null } }
            }
            Button { text: "Close"; Layout.alignment: Qt.AlignRight; onClicked: searchPopup.close() }
        }
    }

    /* Modify */
    Popup {
        id: modifyPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 520; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Modify Reservation"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            GridLayout {
                columns: 2; columnSpacing: 10; rowSpacing: 8; Layout.fillWidth: true
                Label { text: "Reservation ID:"; color: "#f5f5f5" }
                TextField { id: modifyIdField; Layout.fillWidth: true; placeholderText: "e.g. 1001" }
                Label { text: "New nights:"; color: "#f5f5f5" }
                SpinBox { id: modifyNightsBox; from: 1; to: 365; value: 1; editable: true; Layout.fillWidth: true }
                Label { text: "New tier:"; color: "#f5f5f5" }
                ComboBox { id: modifyTierBox; Layout.fillWidth: true; model: ["1 - Silver / Comfort", "2 - Gold / Club", "3 - VIP / Royal"] }
                Label { text: "New phone (optional):"; color: "#f5f5f5" }
                TextField { id: modifyPhoneField; Layout.fillWidth: true; placeholderText: "Leave empty to keep current phone" }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Cancel"; onClicked: modifyPopup.close() }
                Button {
                    text: "Apply Changes"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 130; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: {
                        const id = parseInt(modifyIdField.text); if (isNaN(id)) { showStatus("Enter a valid reservation ID.", true); return }
                        const tier = modifyTierBox.currentIndex + 1
                        const ok = hotelBridge.modifyReservation(id, modifyNightsBox.value, tier)
                        if (ok && modifyPhoneField.text.trim().length > 0) hotelBridge.updateGuestContact(id, modifyPhoneField.text)
                        if (ok) { modifyPopup.close(); refreshReservationsView() }
                    }
                }
            }
        }
    }

    /* Delete */
    Popup {
        id: deletePopup
        modal: true; focus: true; anchors.centerIn: parent; width: 440; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Delete / Cancel Reservation"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            Label { text: "Cancelling a reservation releases its assigned room."; color: "#b0a8a8"; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            TextField { id: deleteIdField; Layout.fillWidth: true; placeholderText: "Reservation ID" }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Cancel"; onClicked: deletePopup.close() }
                Button {
                    text: "Delete Reservation"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 150; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: {
                        const id = parseInt(deleteIdField.text); if (isNaN(id)) { showStatus("Enter a valid reservation ID.", true); return }
                        if (hotelBridge.deleteReservation(id)) { deletePopup.close(); refreshReservationsView() }
                    }
                }
            }
        }
    }

    /* Swap rooms */
    Popup {
        id: swapPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 520; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Swap Rooms (Object Interaction)"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            GridLayout {
                columns: 2; columnSpacing: 10; rowSpacing: 8; Layout.fillWidth: true
                Label { text: "Reservation A ID:"; color: "#f5f5f5" }
                TextField { id: swapAField; Layout.fillWidth: true; placeholderText: "e.g. 1001" }
                Label { text: "Reservation B ID:"; color: "#f5f5f5" }
                TextField { id: swapBField; Layout.fillWidth: true; placeholderText: "e.g. 1002" }
            }
            CheckBox { id: enforceCapacityCheck; checked: true; text: "Enforce capacity compatibility" }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Cancel"; onClicked: swapPopup.close() }
                Button {
                    text: "Swap Rooms"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 120; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: {
                        const a = parseInt(swapAField.text); const b = parseInt(swapBField.text)
                        if (isNaN(a) || isNaN(b)) { showStatus("Enter valid reservation IDs.", true); return }
                        if (hotelBridge.swapRooms(a, b, enforceCapacityCheck.checked)) { swapPopup.close(); refreshReservationsView() }
                    }
                }
            }
        }
    }

    /* Statistics */
    Popup {
        id: statsPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 500; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        property var statsData: ({})
        function refresh() { statsData = hotelBridge.statistics() }
        onOpened: refresh()
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Hotel Statistics"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            GridLayout {
                columns: 2; columnSpacing: 14; rowSpacing: 8; Layout.fillWidth: true
                Label { text: "Total rooms:"; color: "#b0a8a8" }        Label { text: String(statsPopup.statsData.totalRooms || 0); font.bold: true; color: "#f5f5f5" }
                Label { text: "Occupied rooms:"; color: "#b0a8a8" }     Label { text: String(statsPopup.statsData.occupiedRooms || 0); font.bold: true; color: "#f5f5f5" }
                Label { text: "Available rooms:"; color: "#b0a8a8" }    Label { text: String(statsPopup.statsData.availableRooms || 0); font.bold: true; color: "#f5f5f5" }
                Label { text: "Active reservations:"; color: "#b0a8a8" } Label { text: String(statsPopup.statsData.activeReservations || 0); font.bold: true; color: "#f5f5f5" }
                Label { text: "Occupancy rate:"; color: "#b0a8a8" }     Label { text: Number(statsPopup.statsData.occupancyRate || 0).toFixed(1) + "%"; font.bold: true; color: "#f5f5f5" }
                Label { text: "Total revenue:"; color: "#b0a8a8" }      Label { text: "$" + Number(statsPopup.statsData.totalRevenue || 0).toFixed(2); font.bold: true; color: "#f87171" }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight; spacing: 8
                Button { text: "Refresh"; onClicked: statsPopup.refresh() }
                Button { text: "Close"; onClicked: statsPopup.close() }
            }
        }
    }

    /* Floor inspection */
    Popup {
        id: floorPopup
        modal: true; focus: true; anchors.centerIn: parent; width: 760; height: 500; padding: 18; z: 50
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { color: "#141418"; radius: 10; border.color: "#4a151b" }
        property var floorRooms: []
        function refresh() { floorRooms = hotelBridge.roomsOnFloor(floorSpin.value) }
        onOpened: refresh()
        ColumnLayout {
            anchors.fill: parent; spacing: 10
            Label { text: "Inspect Rooms by Floor"; font.pixelSize: 20; font.bold: true; color: "#f5f5f5" }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Label { text: "Floor (1-50):"; color: "#f5f5f5" }
                SpinBox { id: floorSpin; from: 1; to: 50; value: 1; editable: true }
                Button {
                    text: "Inspect"; highlighted: true
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 90; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    onClicked: floorPopup.refresh()
                }
                Item { Layout.fillWidth: true }
                Label { text: "Results: " + floorPopup.floorRooms.length; color: "#b0a8a8" }
                Button { text: "Close"; onClicked: floorPopup.close() }
            }
            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; color: "#f5f5f5"; radius: 6; border.color: "#d7dde6"
                ListView {
                    anchors.fill: parent; anchors.margins: 8; clip: true; spacing: 6; model: floorPopup.floorRooms
                    delegate: Rectangle {
                        required property var modelData
                        width: ListView.view.width; height: 50; radius: 4
                        color: modelData.occupied ? "#2a1215" : "#1a1a1f"
                        border.color: modelData.occupied ? "#7f1d1d" : "#3a1518"
                        RowLayout {
                            anchors.fill: parent; anchors.margins: 8; spacing: 10
                            Label { text: "Room #" + modelData.roomNumber; font.bold: true; color: "#f5f5f5"; Layout.preferredWidth: 100 }
                            Label { text: modelData.type; color: "#d4caca"; Layout.preferredWidth: 90 }
                            Label { text: "Cap " + modelData.capacity; color: "#d4caca"; Layout.preferredWidth: 70 }
                            Label { text: "Floor " + modelData.floor; color: "#d4caca"; Layout.preferredWidth: 70 }
                            Label { text: "$" + Number(modelData.rate).toFixed(2) + "/night"; color: "#d4caca"; Layout.fillWidth: true }
                            Label { text: modelData.occupied ? "Occupied" : "Available"; font.bold: true; color: modelData.occupied ? "#f87171" : "#f5f5f5" }
                        }
                    }
                    Label { anchors.centerIn: parent; visible: parent.count === 0; text: "No rooms found on this floor."; color: "#a3a3a3" }
                }
            }
        }
    }

    // Legacy loading overlay kept hidden (cover is the default launch screen).
    CoverView {
        id: coverView
        anchors.fill: parent
        z: 80
        visible: !window.showMainView
        lobbyReady: modelLoader.item ? modelLoader.item.lobbyLoaded : false
        managerReady: modelLoader.item ? modelLoader.item.managerLoaded : false
        lobbyStatus: modelLoader.item ? modelLoader.item.lobbyStatusText : "Pending"
        managerStatus: modelLoader.item ? modelLoader.item.managerStatusText : "Pending"
        previewImageUrl: window.resolvedPreviewUrl
        previewImageAvailable: (typeof previewAppExists !== "undefined" && previewAppExists) || (typeof previewSourceExists !== "undefined" && previewSourceExists)
        audioMuted: window.audioMuted
        onEnterRequested: window.enterShowcase()
        onToggleMuteRequested: window.toggleAudioMute()
    }
    LoadingOverlay {
        id: loadingOverlay
        anchors.fill: parent
        visible: false
        opacity: 0
        lobbyReady: modelLoader.item ? modelLoader.item.lobbyLoaded : false
        managerReady: modelLoader.item ? modelLoader.item.managerLoaded : false
        lobbyStatus: modelLoader.item ? modelLoader.item.lobbyStatusText : "Initializing..."
        managerStatus: modelLoader.item ? modelLoader.item.managerStatusText : "Initializing..."
        autoEnterWhenReady: false
        onSkipRequested: window.enterMainUi("manual_button")
        onTimeoutReached: console.log("[Loading] timeout reached; waiting for manual enter")
    }
    Timer {
        id: notificationDismissTimer
        repeat: false
        running: false
        onTriggered: window.dismissNotification()
    }

    /* Centered notification overlay (success / error / info). */
    Item {
        id: notificationLayer
        anchors.fill: parent
        z: 90
        visible: window.notificationVisible
        enabled: window.notificationVisible

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: window.notificationVisible ? 0.35 : 0.0
            Behavior on opacity { NumberAnimation { duration: 180 } }
        }

        MouseArea {
            anchors.fill: parent
            enabled: window.notificationVisible
            acceptedButtons: Qt.AllButtons
            onClicked: {
                if (window.notificationType !== "error")
                    window.dismissNotification()
            }
        }

        Rectangle {
            id: notificationCard
            width: Math.min(parent.width * 0.42, 560)
            implicitHeight: cardContent.implicitHeight + 44
            radius: 12
            color: "#141418"
            border.width: 1
            border.color: window.notificationType === "error" ? "#dc2626" : (window.notificationType === "success" ? "#b91c1c" : "#4a151b")
            anchors.centerIn: parent
            opacity: window.notificationVisible ? 1.0 : 0.0
            scale: window.notificationVisible ? 1.0 : 0.96

            Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

            // Prevent click-through to dismiss area when clicking card.
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: (mouse) => { mouse.accepted = true } }

            ColumnLayout {
                id: cardContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 22
                spacing: 14

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 54
                    height: 54
                    radius: 27
                    color: window.notificationType === "error" ? "#2a1215" : "#1a1213"
                    border.color: window.notificationType === "error" ? "#dc2626" : "#b91c1c"
                    border.width: 1

                    Label {
                        anchors.centerIn: parent
                        text: window.notificationType === "error" ? "!" : (window.notificationType === "success" ? "✓" : "i")
                        color: window.notificationType === "error" ? "#f87171" : "#f5f5f5"
                        font.pixelSize: 24
                        font.bold: true
                    }
                }

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: window.notificationTitle
                    color: "#f5f5f5"
                    font.pixelSize: 24
                    font.bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#3a1518"
                }

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: window.notificationMessage
                    color: "#d4caca"
                    font.pixelSize: 14
                    lineHeight: 1.25
                }

                Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    visible: window.notificationType !== "error" && window.notificationAutoDismissMs > 0
                    text: "This message will close automatically."
                    color: "#a3a3a3"
                    font.pixelSize: 11
                }

                Item { Layout.preferredHeight: 4 }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 160
                    text: window.notificationType === "error" ? "Dismiss" : "OK"
                    contentItem: Text { text: parent.text; font: parent.font; color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { implicitWidth: 120; implicitHeight: 40; radius: 6; color: parent.down ? "#991b1b" : (parent.hovered ? "#ef4444" : "#dc2626"); border.color: "#f87171" }
                    highlighted: true
                    onClicked: window.dismissNotification()
                }
            }
        }
    }
    Shortcut {
        sequence: "F2"
        context: Qt.ApplicationShortcut
        onActivated: window.debugToolsVisible = !window.debugToolsVisible
    }

    Component.onCompleted: {
        // Enforce exact requested startup camera pose (no saved-state override).
        mainCamera.position = Qt.vector3d(348.87, -15.48, -941.71)
        mainCamera.eulerRotation = Qt.vector3d(3.80, -5.40, 0)
        mainCamera.fieldOfView = 60
        window.cameraLocked = true

        logLine("Main.qml loaded")
        logLine("Startup camera fixed: pos(348.87,-15.48,-941.71) rot(3.80,-5.40,0) fov=60")
        logLine("appDir=" + (typeof appDir !== "undefined" ? appDir : "n/a"))
        logLine("sourceDir=" + (typeof sourceDir !== "undefined" ? sourceDir : "n/a"))
        logLine("diagnostics: " + diagnosticsText)
        showStatus("Hotel system ready.", false)
        refreshReservationsView()
        camController.forceActiveFocus()
    }
    onDiagnosticsTextChanged: {
        logLine("diagnostics: " + diagnosticsText)
    }
}











