import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils

/* ============================================================
 * GlbRuntimeLoader.qml
 * Actual RuntimeLoader usage isolated here.
 * ============================================================ */
Node {
    id: root

    property bool lobbyLoaded: lobbyLoader.status === RuntimeLoader.Success
    property bool managerLoaded: managerLoader.status === RuntimeLoader.Success
    property string lobbyStatusText: statusName(lobbyLoader.status)
    property string managerStatusText: statusName(managerLoader.status)
    property string lobbyErrorText: lobbyLoader.errorString
    property string managerErrorText: managerLoader.errorString
    property string lobbyActiveUrl: lobbyLoader.source
    property string managerActiveUrl: managerLoader.source

    readonly property string lobbyPrimaryUrl: (typeof lobbyAppUrl !== "undefined" && lobbyAppUrl.length > 0) ? lobbyAppUrl : (appDir + "/3d_modula/restaurant_in_the_evening.glb")
    readonly property string managerPrimaryUrl: (typeof managerAppUrl !== "undefined" && managerAppUrl.length > 0) ? managerAppUrl : (appDir + "/3d_modula/man.glb")
    readonly property string lobbyFallbackUrl2: (typeof lobbySourceUrl !== "undefined" && lobbySourceUrl.length > 0) ? lobbySourceUrl : (sourceDir + "/3d_modula/restaurant_in_the_evening.glb")
    readonly property string managerFallbackUrl2: (typeof managerSourceUrl !== "undefined" && managerSourceUrl.length > 0) ? managerSourceUrl : (sourceDir + "/3d_modula/man.glb")

    function statusName(status) {
        if (status === RuntimeLoader.Empty) return "Empty"
        if (status === RuntimeLoader.Loading) return "Loading"
        if (status === RuntimeLoader.Success) return "Success"
        if (status === RuntimeLoader.Error) return "Error"
        return "Unknown(" + status + ")"
    }

    function playGreeting() { managerGreetingAnim.restart() }
    function playVip() { managerVipAnim.restart() }

    Node {
        id: lobbyNode
        position: Qt.vector3d(0, -10, -120)
        scale: Qt.vector3d(100, 100, 100)

        RuntimeLoader {
            id: lobbyLoader
            source: root.lobbyPrimaryUrl
            property bool triedFallback: false
            onStatusChanged: {
                console.log("[Assets] lobby status=", root.statusName(status), "url=", source, "error=", errorString)
                if (status === RuntimeLoader.Error && !triedFallback) {
                    triedFallback = true
                    console.warn("[Assets] lobby retrying with sourceDir fallback:", root.lobbyFallbackUrl2)
                    source = root.lobbyFallbackUrl2
                }
            }
        }
    }

    Node {
        id: managerModelRoot
        position: Qt.vector3d(0, 0, 40)
        scale: Qt.vector3d(100, 100, 100)

        RuntimeLoader {
            id: managerLoader
            source: root.managerPrimaryUrl
            property bool triedFallback: false
            onStatusChanged: {
                console.log("[Assets] manager status=", root.statusName(status), "url=", source, "error=", errorString)
                if (status === RuntimeLoader.Error && !triedFallback) {
                    triedFallback = true
                    console.warn("[Assets] manager retrying with sourceDir fallback:", root.managerFallbackUrl2)
                    source = root.managerFallbackUrl2
                }
            }
        }
    }

    SequentialAnimation {
        id: managerGreetingAnim
        running: false
        NumberAnimation { target: managerModelRoot; property: "eulerRotation.y"; to: 20; duration: 260; easing.type: Easing.InOutQuad }
        NumberAnimation { target: managerModelRoot; property: "eulerRotation.y"; to: -20; duration: 340; easing.type: Easing.InOutQuad }
        NumberAnimation { target: managerModelRoot; property: "eulerRotation.y"; to: 0; duration: 260; easing.type: Easing.InOutQuad }
    }

    SequentialAnimation {
        id: managerVipAnim
        running: false
        ParallelAnimation {
            NumberAnimation { target: managerModelRoot; property: "scale.x"; to: 108; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: managerModelRoot; property: "scale.y"; to: 108; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: managerModelRoot; property: "scale.z"; to: 108; duration: 180; easing.type: Easing.OutQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: managerModelRoot; property: "scale.x"; to: 100; duration: 220; easing.type: Easing.InOutQuad }
            NumberAnimation { target: managerModelRoot; property: "scale.y"; to: 100; duration: 220; easing.type: Easing.InOutQuad }
            NumberAnimation { target: managerModelRoot; property: "scale.z"; to: 100; duration: 220; easing.type: Easing.InOutQuad }
        }
    }
}

