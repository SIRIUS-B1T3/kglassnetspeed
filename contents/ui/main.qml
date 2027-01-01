import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

PlasmoidItem {
    id: root

    // En küçük kart boyutu varsayılan olarak tanımlandı
    width: 140
    height: 54
    Layout.minimumWidth: isOnPanel ? 110 : 130
    Layout.minimumHeight: isOnPanel ? 24 : 48
    Layout.maximumWidth: isOnPanel ? 260 : 9999
    Layout.maximumHeight: isOnPanel ? 64 : 9999

    readonly property int gridCols: 12
    readonly property int gridRows: 8
    readonly property real marginOffset: 12
    readonly property real cellWidth: Math.max(8, (root.width - (marginOffset * 2)) / gridCols)
    readonly property real cellHeight: Math.max(8, (root.height - (marginOffset * 2)) / gridRows)

    readonly property bool isOnPanel: Plasmoid.formFactor !== PlasmaCore.Types.Planar
    readonly property bool effectiveEditMode: !isOnPanel && (Plasmoid.editMode || Plasmoid.configuration.editMode)
    readonly property int shadowPad: (!isOnPanel && Plasmoid.configuration.cardShadow) ? 6 : 0
    readonly property real effectiveCardOpacity: {
        const raw = Plasmoid.configuration.cardOpacity
        if (isOnPanel) return Math.min(raw, 0.45)
        return Plasmoid.configuration.enableBlur ? Math.min(raw, 0.62) : raw
    }

    property var desktopWallpaperItem: null
    property rect wallpaperSourceRect: Qt.rect(0, 0, 1, 1)
    readonly property real cardSceneX: mainCard.Kirigami.ScenePosition.x
    readonly property real cardSceneY: mainCard.Kirigami.ScenePosition.y
    onCardSceneXChanged: Qt.callLater(updateWallpaperRect)
    onCardSceneYChanged: Qt.callLater(updateWallpaperRect)

    // Sistem temasının koyu / açık olduğunu canlı algılar
    readonly property bool isDarkTheme: {
        const bg = Kirigami.Theme.backgroundColor
        return ((0.299 * bg.r) + (0.587 * bg.g) + (0.114 * bg.b)) < 0.5
    }
    readonly property bool useAutoDark: (Plasmoid.configuration.autoTheme !== false) && isDarkTheme

    // Tema uyumlu efektif renkler (Koyu temada koyu cam, açık temada açık cam)
    readonly property color effectiveCardBgColor: useAutoDark
        ? Kirigami.Theme.backgroundColor
        : Plasmoid.configuration.cardBgColor
    readonly property color effectiveCardBorderColor: useAutoDark
        ? Qt.rgba(1, 1, 1, 0.24)
        : Plasmoid.configuration.cardBorderColor
    readonly property color effectiveIconCapsuleColor: useAutoDark
        ? Qt.lighter(Kirigami.Theme.backgroundColor, 1.38)
        : Plasmoid.configuration.iconCapsuleColor
    readonly property color effectiveIconColor: Plasmoid.configuration.useSystemIconColor
        ? Kirigami.Theme.textColor
        : (useAutoDark ? Kirigami.Theme.highlightColor : Plasmoid.configuration.customIconColor)
    readonly property color effectiveTextCapsuleColor: useAutoDark
        ? Qt.lighter(Kirigami.Theme.backgroundColor, 1.25)
        : Plasmoid.configuration.textCapsuleColor
    readonly property color effectiveDownloadColor: useAutoDark
        ? Kirigami.Theme.textColor
        : Plasmoid.configuration.downloadColor
    readonly property color effectiveUploadColor: useAutoDark
        ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.78)
        : Plasmoid.configuration.uploadColor
    readonly property color effectiveGaugeCapsuleColor: useAutoDark
        ? Qt.darker(Kirigami.Theme.backgroundColor, 1.3)
        : Plasmoid.configuration.gaugeCapsuleColor
    readonly property color effectiveGaugeDownColor: useAutoDark
        ? "#38bdf8"
        : Plasmoid.configuration.gaugeDownColor
    readonly property color effectiveGaugeUpColor: useAutoDark
        ? "#a78bfa"
        : Plasmoid.configuration.gaugeUpColor
    readonly property color effectiveGaugeTrackColor: useAutoDark
        ? Qt.rgba(1, 1, 1, 0.20)
        : Plasmoid.configuration.gaugeTrackColor

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Loader {
        id: blurHelperLoader
        source: "BlurBridge.qml"
        onStatusChanged: {
            if (status === Loader.Ready) {
                root.scheduleBlurSync()
            }
        }
    }

    Timer {
        id: settleTimer
        interval: 60
        repeat: false
        onTriggered: root.syncBlur()
    }

    Timer {
        id: themeTimer60
        interval: 60
        repeat: false
        onTriggered: root.reapplyAfterThemeChange()
    }

    Timer {
        id: themeTimer380
        interval: 380
        repeat: false
        onTriggered: root.reapplyAfterThemeChange()
    }

    Timer {
        id: themeTimer900
        interval: 900
        repeat: false
        onTriggered: root.reapplyAfterThemeChange()
    }

    function stopAllBlurTimers() {
        settleTimer.stop()
        themeTimer60.stop()
        themeTimer380.stop()
        themeTimer900.stop()
    }

    function clearWindowBlur() {
        const win = root.Window.window
        const helper = blurHelperLoader.item
        if (win && helper) {
            helper.clearBlur(win)
        }
    }

    function updateWallpaperRect() {
        if (!desktopWallpaperItem || mainCard.width <= 0 || mainCard.height <= 0) {
            return
        }
        const pt = mainCard.mapToItem(desktopWallpaperItem, 0, 0)
        wallpaperSourceRect = Qt.rect(pt.x, pt.y, mainCard.width, mainCard.height)
    }

    function syncBlur() {
        const win = root.Window.window
        const helper = blurHelperLoader.item
        if (!helper) return

        // Masaüstü modunda duvar kağıdı öğesini bul ve canlı GPU bulanıklığı için güncelle
        if (!root.isOnPanel && !desktopWallpaperItem) {
            const wp = helper.findWallpaperItem(root)
            if (wp) {
                desktopWallpaperItem = wp
            }
        }

        if (desktopWallpaperItem) {
            updateWallpaperRect()
            // Masaüstü penceresi (DesktopView) arkasında başka pencere olmadığından
            // gerçek duvar kağıdı bulanıklığı ShaderEffectSource + MultiEffect ile yapılır.
            return
        }

        if (!win) return

        if (!root.visible || !Plasmoid.configuration.enableBlur || mainCard.width <= 0 || mainCard.height <= 0) {
            helper.clearBlur(win)
            return
        }

        const pt = root.mapToItem(null, 0, 0)
        helper.applyBlur(
            win,
            Math.round(pt.x),
            Math.round(pt.y),
            Math.round(root.width),
            Math.round(root.height),
            Math.round(mainCard.radius),
            root.shadowPad,
            true,
            root.useAutoDark ? 1.12 : 1.06,
            root.useAutoDark ? 1.08 : 1.04,
            1.15
        )
    }

    function scheduleBlurSync() {
        if (!root.visible) {
            stopAllBlurTimers()
            clearWindowBlur()
            return
        }
        Qt.callLater(root.syncBlur)
        settleTimer.restart()
    }

    function reapplyAfterThemeChange() {
        if (!root.visible) return
        Plasmoid.backgroundHints = PlasmaCore.Types.NoBackground
        root.syncBlur()
    }

    function scheduleThemeReapply() {
        if (!root.visible) return
        themeTimer60.restart()
        themeTimer380.restart()
        themeTimer900.restart()
    }

    onVisibleChanged: {
        if (visible) {
            scheduleBlurSync()
        } else {
            stopAllBlurTimers()
            clearWindowBlur()
        }
    }

    onWidthChanged: Qt.callLater(syncBlur)
    onHeightChanged: Qt.callLater(syncBlur)
    onXChanged: Qt.callLater(syncBlur)
    onYChanged: Qt.callLater(syncBlur)
    onShadowPadChanged: Qt.callLater(syncBlur)
    onIsDarkThemeChanged: scheduleThemeReapply()

    Window.onWindowChanged: {
        if (Window.window && root.visible) {
            scheduleBlurSync()
        }
    }

    Connections {
        target: Plasmoid.configuration
        function onEnableBlurChanged() {
            root.scheduleBlurSync()
        }
        function onCardRadiusChanged() {
            Qt.callLater(root.syncBlur)
        }
        function onCardShadowChanged() {
            Qt.callLater(root.syncBlur)
        }
    }

    Connections {
        target: Kirigami.Theme
        ignoreUnknownSignals: true
        function onBackgroundColorChanged() {
            root.scheduleThemeReapply()
        }
    }

    property string activeIconName: "network-offline"
    property string activeNetworkLabel: "Ağa Bağlı Değil"
    property real downBytesPerSec: 0
    property real upBytesPerSec: 0
    property real lastRxBytes: -1
    property real lastTxBytes: -1
    property double lastTimestamp: 0
    property string lastMonitoredInterface: Plasmoid.configuration.networkInterface || "auto"

    readonly property string downloadTextLine: (Plasmoid.configuration.downloadPrefix ? Plasmoid.configuration.downloadPrefix + " " : "") + root.formatSpeed(root.downBytesPerSec)
    readonly property string uploadTextLine: (Plasmoid.configuration.uploadPrefix ? Plasmoid.configuration.uploadPrefix + " " : "") + root.formatSpeed(root.upBytesPerSec)

    readonly property string firstLineText: Plasmoid.configuration.uploadFirst ? uploadTextLine : downloadTextLine
    readonly property color firstLineColor: Plasmoid.configuration.uploadFirst ? root.effectiveUploadColor : root.effectiveDownloadColor

    readonly property string secondLineText: Plasmoid.configuration.uploadFirst ? downloadTextLine : uploadTextLine
    readonly property color secondLineColor: Plasmoid.configuration.uploadFirst ? root.effectiveDownloadColor : root.effectiveUploadColor

    PlasmaNM.NetworkStatus {
        id: networkStatus
        onActiveConnectionsChanged: root.refreshNetworkState()
    }

    PlasmaNM.ConnectionIcon {
        id: connectionIcon
        onConnectionIconChanged: root.refreshNetworkState()
        onConnectionTooltipIconChanged: root.refreshNetworkState()
    }

    Connections {
        target: networkStatus
        ignoreUnknownSignals: true
        function onNetworkStatusChanged() {
            root.refreshNetworkState()
        }
        function onConnectivityChanged() {
            root.refreshNetworkState()
        }
    }

    function refreshNetworkState() {
        const icon = connectionIcon.connectionIcon
        const rawActive = networkStatus.activeConnections
        let statusText = ""

        if (typeof rawActive === "string") {
            statusText = rawActive
        } else if (rawActive && typeof rawActive.toString === "function") {
            statusText = rawActive.toString()
        }

        let stateStr = ""
        if (networkStatus.networkStatus !== undefined && networkStatus.networkStatus !== null) {
            stateStr = String(networkStatus.networkStatus).toLowerCase()
        }

        const isDisconnected =
            stateStr.indexOf("disconnected") !== -1 ||
            stateStr.indexOf("disconnecting") !== -1 ||
            (!statusText || statusText.trim() === "" || statusText.toLowerCase().indexOf("disconnected") !== -1)

        if (isDisconnected) {
            activeIconName = "network-offline"
            activeNetworkLabel = "Ağa Bağlı Değil"
            return
        }

        activeIconName = (icon && icon !== "") ? icon : "network-wired"

        const cleanName = statusText.replace(/^.*?:\s*/, "").trim()
        const lowerIcon = String(activeIconName).toLowerCase()
        const lowerName = cleanName.toLowerCase()

        if (lowerIcon.indexOf("wired") !== -1 || lowerIcon.indexOf("ethernet") !== -1 || lowerName.indexOf("wired") !== -1 || lowerName.indexOf("kablolu") !== -1) {
            activeNetworkLabel = "Ethernet Ağı"
        } else if (cleanName.length > 0 && lowerName !== "0") {
            activeNetworkLabel = cleanName + " ağı"
        } else {
            activeNetworkLabel = "Aktif Ağ"
        }
    }

    function isVirtualInterface(iface) {
        return iface === "lo" ||
            iface.startsWith("virbr") ||
            iface.startsWith("docker") ||
            iface.startsWith("veth") ||
            iface.startsWith("br-") ||
            iface.startsWith("podman") ||
            iface.startsWith("cni") ||
            iface.startsWith("vboxnet") ||
            iface.startsWith("vmnet") ||
            iface.startsWith("tun") ||
            iface.startsWith("tap") ||
            iface.startsWith("wg") ||
            iface.startsWith("tailscale")
    }

    Component.onCompleted: {
        refreshNetworkState()
        scheduleBlurSync()
    }

    Component.onDestruction: {
        stopAllBlurTimers()
        clearWindowBlur()
    }

    Plasma5Support.DataSource {
        id: netDataSource
        engine: "executable"
        connectedSources: ["cat /proc/net/dev"]
        interval: Plasmoid.configuration.speedUpdateInterval || 1000

        onNewData: (sourceName, data) => {
            if (!data["stdout"]) return

            const selectedIface = (Plasmoid.configuration.networkInterface || "auto").trim()
            if (selectedIface !== root.lastMonitoredInterface) {
                root.lastMonitoredInterface = selectedIface
                root.lastRxBytes = -1
                root.lastTxBytes = -1
                root.lastTimestamp = 0
                root.downBytesPerSec = 0
                root.upBytesPerSec = 0
            }

            const lines = data["stdout"].split("\n")
            let totalRx = 0
            let totalTx = 0

            for (let i = 2; i < lines.length; i++) {
                const line = lines[i].trim()
                if (!line) continue
                const parts = line.split(":")
                if (parts.length < 2) continue
                const iface = parts[0].trim()

                if (selectedIface === "" || selectedIface === "auto") {
                    if (root.isVirtualInterface(iface)) {
                        continue
                    }
                } else if (iface !== selectedIface) {
                    continue
                }

                const stats = parts[1].trim().split(/\s+/)
                if (stats.length >= 9) {
                    totalRx += parseFloat(stats[0]) || 0
                    totalTx += parseFloat(stats[8]) || 0
                }
            }

            const now = Date.now()
            if (root.lastRxBytes >= 0 && root.lastTimestamp > 0) {
                const dt = (now - root.lastTimestamp) / 1000.0
                if (dt > 0 && dt < 30) {
                    root.downBytesPerSec = Math.max(0, (totalRx - root.lastRxBytes) / dt)
                    root.upBytesPerSec = Math.max(0, (totalTx - root.lastTxBytes) / dt)
                } else if (dt >= 30) {
                    root.downBytesPerSec = 0
                    root.upBytesPerSec = 0
                }
            }
            root.lastRxBytes = totalRx
            root.lastTxBytes = totalTx
            root.lastTimestamp = now
        }
    }

    function formatSpeed(bytesPerSec) {
        const useBits = Plasmoid.configuration.speedUnit === 1
        if (useBits) {
            const bitsPerSec = bytesPerSec * 8.0
            if (bitsPerSec < 1000) return bitsPerSec.toFixed(0) + " bps"
            const kbps = bitsPerSec / 1000.0
            if (kbps < 1000) return kbps.toFixed(1).replace(".", ",") + " Kbps"
            const mbps = kbps / 1000.0
            if (mbps < 1000) return mbps.toFixed(1).replace(".", ",") + " Mbps"
            const gbps = mbps / 1000.0
            return gbps.toFixed(2).replace(".", ",") + " Gbps"
        }

        if (bytesPerSec < 1024) return bytesPerSec.toFixed(0) + " B/s"
        const kb = bytesPerSec / 1024.0
        if (kb < 1024) return kb.toFixed(1).replace(".", ",") + " KB/s"
        const mb = kb / 1024.0
        if (mb < 1024) return mb.toFixed(1).replace(".", ",") + " MB/s"
        const gb = mb / 1024.0
        return gb.toFixed(2).replace(".", ",") + " GB/s"
    }

    function openNetworkSettings() {
        try {
            KCM.KCMLauncher.openSystemSettings("kcm_networkmanagement")
        } catch (e) {
            Qt.openUrlExternally("systemsettings://kcm_networkmanagement")
        }
    }

    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        enabled: !root.effectiveEditMode
        mainText: root.activeNetworkLabel
        subText: {
            const iface = (Plasmoid.configuration.networkInterface || "auto").trim()
            const ifaceLine = (iface && iface !== "auto") ? ("\nArayüz: " + iface) : ""
            return "İndirme: " + root.formatSpeed(root.downBytesPerSec) +
                   "  •  Yükleme: " + root.formatSpeed(root.upBytesPerSec) +
                   ifaceLine +
                   "\n(Ağ ayarlarını açmak için tıklayın)"
        }
    }

    component NetworkGridBlock: Item {
        id: blockContainer

        required property string blockPrefix
        required property string blockTitle
        required property bool isIsland
        required property bool enableShadow
        required property color capsuleColor
        required property real capsuleOpacity
        required property int capsuleRadius

        property bool isDragging: false
        property bool isResizing: false
        property int dragCol: 0
        property int dragRow: 0
        property int dragSpanX: 1
        property int dragSpanY: 1

        // Bağlamayı (binding) kırmadan sürükleme ve ayar değişikliklerini senkronize tutar
        readonly property int liveCol: isDragging ? dragCol : Plasmoid.configuration[blockPrefix + "Col"]
        readonly property int liveRow: isDragging ? dragRow : Plasmoid.configuration[blockPrefix + "Row"]
        readonly property int liveSpanX: isResizing ? dragSpanX : Plasmoid.configuration[blockPrefix + "SpanX"]
        readonly property int liveSpanY: isResizing ? dragSpanY : Plasmoid.configuration[blockPrefix + "SpanY"]

        x: root.marginOffset + liveCol * root.cellWidth
        y: root.marginOffset + liveRow * root.cellHeight
        width: Math.max(root.cellWidth, liveSpanX * root.cellWidth)
        height: Math.max(root.cellHeight, liveSpanY * root.cellHeight)
        clip: false

        Behavior on x { enabled: !root.effectiveEditMode; NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
        Behavior on y { enabled: !root.effectiveEditMode; NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
        Behavior on width { enabled: !root.effectiveEditMode; NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
        Behavior on height { enabled: !root.effectiveEditMode; NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

        // Widget büyütüldüğünde kapsül köşesinin aşırı sünmesini önleyen oranlı yuvarlama
        Rectangle {
            id: innerCapsule
            anchors.fill: parent
            anchors.margins: 3
            visible: blockContainer.isIsland
            radius: Math.min(blockContainer.capsuleRadius, Math.min(width, height) * 0.45)
            color: Qt.rgba(
                blockContainer.capsuleColor.r,
                blockContainer.capsuleColor.g,
                blockContainer.capsuleColor.b,
                blockContainer.capsuleOpacity
            )
            border.color: root.useAutoDark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.4)
            border.width: 1.2
        }

        MultiEffect {
            source: innerCapsule
            anchors.fill: innerCapsule
            visible: blockContainer.isIsland && blockContainer.enableShadow && Plasmoid.configuration.cardShadow
            shadowEnabled: true
            shadowColor: root.useAutoDark ? Qt.rgba(0, 0, 0, 0.40) : Qt.rgba(0, 0, 0, 0.18)
            shadowBlur: 0.5
            shadowVerticalOffset: 4
        }

        Rectangle {
            anchors.fill: parent
            visible: root.effectiveEditMode
            color: Qt.rgba(0.23, 0.51, 0.96, 0.08)
            border.color: "#3b82f6"
            border.width: 1.5
            radius: 6
            z: 10

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                height: 15
                width: titleLbl.width + 8
                color: "#3b82f6"
                radius: 3

                Text {
                    id: titleLbl
                    anchors.centerIn: parent
                    text: blockContainer.blockTitle
                    color: "#ffffff"
                    font.pixelSize: 9
                    font.bold: true
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.effectiveEditMode
            cursorShape: enabled ? Qt.SizeAllCursor : Qt.ArrowCursor
            z: 20
            property real startRootX: 0
            property real startRootY: 0
            property int originCol: 0
            property int originRow: 0

            onPressed: function(mouse) {
                const pt = mapToItem(root, mouse.x, mouse.y)
                startRootX = pt.x
                startRootY = pt.y
                originCol = blockContainer.liveCol
                originRow = blockContainer.liveRow
                blockContainer.dragCol = originCol
                blockContainer.dragRow = originRow
                blockContainer.isDragging = true
                blockContainer.z = 50
            }

            onPositionChanged: function(mouse) {
                if (!blockContainer.isDragging) return
                const pt = mapToItem(root, mouse.x, mouse.y)
                const diffCol = Math.round((pt.x - startRootX) / root.cellWidth)
                const diffRow = Math.round((pt.y - startRootY) / root.cellHeight)

                const minCol = -(blockContainer.liveSpanX - 1)
                const maxCol = root.gridCols - 1
                const minRow = -(blockContainer.liveSpanY - 1)
                const maxRow = root.gridRows - 1

                const nextCol = Math.max(minCol, Math.min(maxCol, originCol + diffCol))
                const nextRow = Math.max(minRow, Math.min(maxRow, originRow + diffRow))

                if (blockContainer.dragCol !== nextCol) blockContainer.dragCol = nextCol
                if (blockContainer.dragRow !== nextRow) blockContainer.dragRow = nextRow
            }

            onReleased: {
                blockContainer.z = (blockPrefix === "gauge" ? 6 : (blockPrefix === "icon" ? 10 : 15))
                Plasmoid.configuration[blockPrefix + "Col"] = blockContainer.dragCol
                Plasmoid.configuration[blockPrefix + "Row"] = blockContainer.dragRow
                blockContainer.isDragging = false
            }

            onCanceled: {
                blockContainer.z = (blockPrefix === "gauge" ? 6 : (blockPrefix === "icon" ? 10 : 15))
                blockContainer.isDragging = false
            }
        }

        Rectangle {
            visible: root.effectiveEditMode
            width: 16; height: 16; radius: 8
            color: "#3b82f6"; border.color: "#ffffff"; border.width: 2
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: -3
            z: 100

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeFDiagCursor
                preventStealing: true

                property real startRootX: 0
                property real startRootY: 0
                property int startSpanX: 1
                property int startSpanY: 1

                onPressed: function(mouse) {
                    const pt = mapToItem(root, mouse.x, mouse.y)
                    startRootX = pt.x
                    startRootY = pt.y
                    startSpanX = blockContainer.liveSpanX
                    startSpanY = blockContainer.liveSpanY
                    blockContainer.dragSpanX = startSpanX
                    blockContainer.dragSpanY = startSpanY
                    blockContainer.isResizing = true
                    blockContainer.z = 50
                }

                onPositionChanged: function(mouse) {
                    if (!blockContainer.isResizing) return
                    const pt = mapToItem(root, mouse.x, mouse.y)
                    const addCols = Math.round((pt.x - startRootX) / root.cellWidth)
                    const addRows = Math.round((pt.y - startRootY) / root.cellHeight)

                    const nextSpanX = Math.max(1, Math.min(root.gridCols * 2, startSpanX + addCols))
                    const nextSpanY = Math.max(1, Math.min(root.gridRows * 2, startSpanY + addRows))

                    if (blockContainer.dragSpanX !== nextSpanX) blockContainer.dragSpanX = nextSpanX
                    if (blockContainer.dragSpanY !== nextSpanY) blockContainer.dragSpanY = nextSpanY
                }

                onReleased: {
                    blockContainer.z = (blockPrefix === "gauge" ? 6 : (blockPrefix === "icon" ? 10 : 15))
                    Plasmoid.configuration[blockPrefix + "SpanX"] = blockContainer.dragSpanX
                    Plasmoid.configuration[blockPrefix + "SpanY"] = blockContainer.dragSpanY
                    blockContainer.isResizing = false
                }

                onCanceled: {
                    blockContainer.z = (blockPrefix === "gauge" ? 6 : (blockPrefix === "icon" ? 10 : 15))
                    blockContainer.isResizing = false
                }
            }
        }
    }

    Item {
        anchors.fill: parent

        // Masaüstü modunda gerçek duvar kağıdı GPU bulanıklığı (yuvarlatılmış köşe maskeli)
        Item {
            id: wallpaperBlurHost
            anchors.fill: mainCard
            visible: !root.isOnPanel && Plasmoid.configuration.enableBlur && root.desktopWallpaperItem !== null
            z: 0

            ShaderEffectSource {
                id: wallpaperCapture
                anchors.fill: parent
                sourceItem: wallpaperBlurHost.visible ? root.desktopWallpaperItem : null
                sourceRect: root.wallpaperSourceRect
                live: wallpaperBlurHost.visible
                hideSource: false
                visible: false
            }

            Rectangle {
                id: wallpaperBlurMask
                anchors.fill: parent
                radius: mainCard.radius
                color: "#ffffff"
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: parent
                source: wallpaperCapture
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                blurMultiplier: 1.0
                saturation: 0.22
                brightness: root.useAutoDark ? -0.06 : 0.04
                maskEnabled: true
                maskSource: wallpaperBlurMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }

        Rectangle {
            id: mainCard
            anchors.fill: parent
            anchors.margins: root.shadowPad
            z: 1
            radius: root.isOnPanel
                    ? Math.min(8, Math.min(width, height) / 3)
                    : Math.min(Plasmoid.configuration.cardRadius, Math.min(width, height) / 2)
            onRadiusChanged: Qt.callLater(root.syncBlur)
            color: Qt.rgba(
                root.effectiveCardBgColor.r,
                root.effectiveCardBgColor.g,
                root.effectiveCardBgColor.b,
                root.effectiveCardOpacity
            )
            border.color: Qt.rgba(
                root.effectiveCardBorderColor.r,
                root.effectiveCardBorderColor.g,
                root.effectiveCardBorderColor.b,
                root.isOnPanel ? 0.2 : (root.useAutoDark ? 0.22 : 0.45)
            )
            border.width: root.isOnPanel ? Math.min(1, Plasmoid.configuration.cardBorderWidth) : Plasmoid.configuration.cardBorderWidth

            // Yumuşak cam parlaklık katmanı (enableBlur açıkken)
            Rectangle {
                anchors.fill: parent
                anchors.margins: parent.border.width
                visible: Plasmoid.configuration.enableBlur
                radius: Math.max(0, parent.radius - parent.border.width)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.useAutoDark ? 0.10 : (root.isOnPanel ? 0.14 : 0.26)) }
                    GradientStop { position: 0.48; color: Qt.rgba(1, 1, 1, root.useAutoDark ? 0.02 : 0.05) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, root.useAutoDark ? 0.12 : 0.04) }
                }
            }
        }

        MultiEffect {
            source: mainCard
            anchors.fill: mainCard
            visible: !root.isOnPanel && Plasmoid.configuration.cardShadow
            shadowEnabled: true
            shadowColor: root.useAutoDark ? Qt.rgba(0, 0, 0, 0.42) : Qt.rgba(0, 0, 0, 0.20)
            shadowBlur: 0.65
            shadowVerticalOffset: 5
            z: -1
        }

        // Panel için kompakt ve taşma yapmayan özel düzen
        RowLayout {
            id: panelLayout
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            spacing: 6
            visible: root.isOnPanel
            z: 5

            Kirigami.Icon {
                visible: Plasmoid.configuration.iconVisible
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: Math.max(16, Math.min(28, root.height * 0.72))
                implicitHeight: implicitWidth
                source: root.activeIconName
                isMask: !Plasmoid.configuration.useSystemIconColor
                color: root.effectiveIconColor
            }

            ColumnLayout {
                visible: Plasmoid.configuration.textVisible
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                readonly property real panelFontSize: Math.max(8, Math.min(root.height * 0.36, 12)) * (Plasmoid.configuration.fontScale || 1.0)

                Text {
                    Layout.fillWidth: true
                    text: root.firstLineText
                    color: root.firstLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: parent.panelFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                }

                Text {
                    Layout.fillWidth: true
                    text: root.secondLineText
                    color: root.secondLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: parent.panelFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                }
            }
        }

        Grid {
            anchors.fill: parent
            anchors.margins: root.marginOffset
            columns: root.gridCols
            rows: root.gridRows
            visible: root.effectiveEditMode
            opacity: 0.25
            z: 1

            Repeater {
                model: root.gridCols * root.gridRows
                Rectangle {
                    width: root.cellWidth
                    height: root.cellHeight
                    color: "transparent"
                    border.color: "#3b82f6"
                    border.width: 0.5
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !root.effectiveEditMode
            cursorShape: Qt.PointingHandCursor
            z: 2
            onClicked: root.openNetworkSettings()
        }

        NetworkGridBlock {
            id: gaugeBlock
            z: 6
            blockPrefix: "gauge"
            blockTitle: "Kadran"
            visible: !root.isOnPanel && Plasmoid.configuration.gaugeVisible
            isIsland: Plasmoid.configuration.gaugeIsland
            enableShadow: Plasmoid.configuration.gaugeShadow
            capsuleColor: root.effectiveGaugeCapsuleColor
            capsuleOpacity: Plasmoid.configuration.gaugeCapsuleOpacity
            capsuleRadius: Plasmoid.configuration.gaugeCapsuleRadius

            AnalogGauge {
                anchors.fill: parent
                anchors.margins: 4
                property real maxBytes: (Plasmoid.configuration.gaugeMaxMbps * 1024 * 1024) / 8.0
                downloadRatio: maxBytes > 0 ? (root.downBytesPerSec / maxBytes) : 0
                uploadRatio: maxBytes > 0 ? (root.upBytesPerSec / maxBytes) : 0
                minVisibleRatio: Plasmoid.configuration.gaugeMinRatio
                downColor: root.effectiveGaugeDownColor
                upColor: root.effectiveGaugeUpColor
                trackColor: root.effectiveGaugeTrackColor
            }
        }

        NetworkGridBlock {
            id: iconBlock
            z: 10
            blockPrefix: "icon"
            blockTitle: "İkon"
            visible: !root.isOnPanel && Plasmoid.configuration.iconVisible
            isIsland: Plasmoid.configuration.iconIsland
            enableShadow: Plasmoid.configuration.iconShadow
            capsuleColor: root.effectiveIconCapsuleColor
            capsuleOpacity: Plasmoid.configuration.iconCapsuleOpacity
            capsuleRadius: Plasmoid.configuration.iconCapsuleRadius

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height) * 0.72
                height: width
                source: root.activeIconName
                isMask: !Plasmoid.configuration.useSystemIconColor
                color: root.effectiveIconColor
            }
        }

        NetworkGridBlock {
            id: textBlock
            z: 15
            blockPrefix: "text"
            blockTitle: "Hız Metni"
            visible: !root.isOnPanel && Plasmoid.configuration.textVisible
            isIsland: Plasmoid.configuration.textIsland
            enableShadow: Plasmoid.configuration.textShadow
            capsuleColor: root.effectiveTextCapsuleColor
            capsuleOpacity: Plasmoid.configuration.textCapsuleOpacity
            capsuleRadius: Plasmoid.configuration.textCapsuleRadius

            readonly property bool isSideBySide: Plasmoid.configuration.textOrientation === 1
            readonly property real scaleFactor: Plasmoid.configuration.fontScale || 1.0
            readonly property real dynamicFontSize: isSideBySide
                ? Math.max(8, Math.min(height * 0.42, (width * 0.46) / 7.5)) * scaleFactor
                : Math.max(9, Math.min(height * 0.34, width * 0.11)) * scaleFactor

            Column {
                id: verticalSpeedCol
                visible: !textBlock.isSideBySide
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 6
                spacing: Math.max(2, parent.height * 0.06)

                Text {
                    width: parent.width
                    text: root.firstLineText
                    color: root.firstLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: textBlock.dynamicFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Plasmoid.configuration.textAlign === 1 ? Text.AlignHCenter : (Plasmoid.configuration.textAlign === 2 ? Text.AlignRight : Text.AlignLeft)
                }

                Text {
                    width: parent.width
                    text: root.secondLineText
                    color: root.secondLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: textBlock.dynamicFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Plasmoid.configuration.textAlign === 1 ? Text.AlignHCenter : (Plasmoid.configuration.textAlign === 2 ? Text.AlignRight : Text.AlignLeft)
                }
            }

            Row {
                id: horizontalSpeedRow
                visible: textBlock.isSideBySide
                anchors.centerIn: parent
                width: Math.max(0, parent.width - 12)
                spacing: Math.max(8, parent.width * 0.04)

                Text {
                    width: (parent.width - parent.spacing) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.firstLineText
                    color: root.firstLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: textBlock.dynamicFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Plasmoid.configuration.textAlign === 1 ? Text.AlignHCenter : (Plasmoid.configuration.textAlign === 2 ? Text.AlignRight : Text.AlignLeft)
                }

                Text {
                    width: (parent.width - parent.spacing) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.secondLineText
                    color: root.secondLineColor
                    font.family: Plasmoid.configuration.fontFamily
                    font.bold: Plasmoid.configuration.fontBold
                    font.pixelSize: textBlock.dynamicFontSize
                    elide: Text.ElideRight
                    horizontalAlignment: Plasmoid.configuration.textAlign === 1 ? Text.AlignHCenter : (Plasmoid.configuration.textAlign === 2 ? Text.AlignRight : Text.AlignLeft)
                }
            }
        }
    }
}
