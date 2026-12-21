import QtQuick
import QtQuick3D

/* ============================================================
 * HotelScene.qml
 * Safe wrapper (no Helpers/AssetUtils import).
 * Loads the actual GLB runtime loader in isolation.
 * ============================================================ */
Node {
    id: root

    property bool lobbyLoaded: innerLoader.item ? (innerLoader.item.lobbyLoaded === true) : false
    property bool managerLoaded: innerLoader.item ? (innerLoader.item.managerLoaded === true) : false
    property bool lobbyError: innerLoader.item ? (innerLoader.item.lobbyStatusText === "Error") : false
    property bool managerError: innerLoader.item ? (innerLoader.item.managerStatusText === "Error") : false
    property string lobbyStatusText: innerLoader.item ? innerLoader.item.lobbyStatusText : ("Loader:" + loaderStatusName(innerLoader.status))
    property string managerStatusText: innerLoader.item ? innerLoader.item.managerStatusText : ("Loader:" + loaderStatusName(innerLoader.status))
    property string lobbyErrorText: innerLoader.item ? innerLoader.item.lobbyErrorText : innerLoaderError
    property string managerErrorText: innerLoader.item ? innerLoader.item.managerErrorText : innerLoaderError
    property string lobbyActiveUrl: innerLoader.item ? innerLoader.item.lobbyActiveUrl : ""
    property string managerActiveUrl: innerLoader.item ? innerLoader.item.managerActiveUrl : ""
    property string innerLoaderError: ""

    function loaderStatusName(status) {
        if (status === Loader3D.Null) return "Null"
        if (status === Loader3D.Ready) return "Ready"
        if (status === Loader3D.Loading) return "Loading"
        if (status === Loader3D.Error) return "Error"
        return "Unknown(" + status + ")"
    }

    function playGreeting() {
        if (innerLoader.item && innerLoader.item.playGreeting)
            innerLoader.item.playGreeting()
    }

    function playVip() {
        if (innerLoader.item && innerLoader.item.playVip)
            innerLoader.item.playVip()
    }

    Loader3D {
        id: innerLoader
        active: true
        source: "GlbRuntimeLoader.qml"
        property bool triedHelpersFallback: false
        onStatusChanged: {
            console.log("[Assets] GlbRuntimeLoader.qml status=", root.loaderStatusName(status))
            if (status === Loader3D.Error && !triedHelpersFallback) {
                triedHelpersFallback = true
                console.warn("[Assets] AssetUtils loader failed, trying Helpers variant...")
                source = "GlbRuntimeLoaderHelpers.qml"
                return
            }
            if (status === Loader3D.Error && triedHelpersFallback) {
                root.innerLoaderError = "Both GlbRuntimeLoader.qml (AssetUtils) and GlbRuntimeLoaderHelpers.qml failed. QtQuick3D runtime GLB loader module is missing from this Qt kit."
                console.warn("[Assets]", root.innerLoaderError)
            }
            if (status === Loader3D.Ready) {
                root.innerLoaderError = ""
                console.log("[Assets] Runtime GLB loader ready:", source)
            }
        }
    }
}
