import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasma5support as Plasma5Support

KCM.SimpleKCM {
    id: page

    property alias cfg_editMode: editModeCheck.checked
    property string cfg_layoutPreset
    property alias cfg_autoTheme: autoThemeCheck.checked
    property alias cfg_cardRadius: radiusSlider.value
    property alias cfg_cardOpacity: opacitySlider.value
    property color cfg_cardBgColor
    property color cfg_cardBorderColor
    property alias cfg_cardBorderWidth: borderSlider.value
    property alias cfg_cardShadow: shadowCheck.checked
    property alias cfg_enableBlur: blurSwitch.checked
    property alias cfg_speedUpdateInterval: speedIntervalSpin.value
    property string cfg_networkInterface

    property var detectedInterfaces: ["auto"]

    readonly property var presetKeys: ["mod-1", "mod-2", "mod-3", "mod-4", "mod-5", "mod-6"]
    readonly property var presetLabels: ["Mod 1", "Mod 2", "Mod 3", "Mod 4", "Mod 5", "Mod 6"]

    function presetIndexForKey(key) {
        const idx = presetKeys.indexOf(key)
        return idx >= 0 ? idx : 0
    }

    function interfaceLabel(iface) {
        return iface === "auto" ? "Otomatik (Fiziksel Arayüzler)" : iface
    }

    function syncInterfaceCombo() {
        const target = cfg_networkInterface || "auto"
        const idx = detectedInterfaces.indexOf(target)
        if (idx >= 0) {
            ifaceCombo.currentIndex = idx
        } else if (target !== "") {
            const copy = detectedInterfaces.slice()
            copy.push(target)
            detectedInterfaces = copy
            ifaceCombo.currentIndex = copy.length - 1
        }
    }

    onCfg_networkInterfaceChanged: syncInterfaceCombo()

    Plasma5Support.DataSource {
        id: ifaceDetector
        engine: "executable"
        connectedSources: ["cat /proc/net/dev"]
        interval: 0

        onNewData: (sourceName, data) => {
            if (!data["stdout"]) return
            const lines = data["stdout"].split("\n")
            const list = ["auto"]
            for (let i = 2; i < lines.length; i++) {
                const line = lines[i].trim()
                if (!line) continue
                const parts = line.split(":")
                if (parts.length < 2) continue
                const iface = parts[0].trim()
                if (iface && iface !== "lo" && list.indexOf(iface) === -1) {
                    list.push(iface)
                }
            }
            page.detectedInterfaces = list
            page.syncInterfaceCombo()
        }
    }

    function applyPreset(presetKey) {
        const presets = {
            "mod-1": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf5",
                    cardBorderColor: "#ffffff", cardBorderWidth: 1, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: true, iconCol: -3, iconRow: -4, iconSpanX: 6, iconSpanY: 7,
                    iconIsland: true, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.85, iconCapsuleRadius: 32,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 4, textRow: -1, textSpanX: 8, textSpanY: 7,
                    textIsland: false, textShadow: false, textCapsuleColor: "#ffffff",
                    textCapsuleOpacity: 0.25, textCapsuleRadius: 14,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.4, fontBold: false, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: false, gaugeCol: 7, gaugeRow: 3, gaugeSpanX: 5, gaugeSpanY: 5,
                    gaugeIsland: true, gaugeShadow: true, gaugeCapsuleColor: "#0f172a",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 16,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.06,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#475569"
                }
            },
            "mod-2": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf5",
                    cardBorderColor: "#ffffff", cardBorderWidth: 1, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: true, iconCol: -3, iconRow: -4, iconSpanX: 6, iconSpanY: 7,
                    iconIsland: true, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.85, iconCapsuleRadius: 32,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 4, textRow: -1, textSpanX: 8, textSpanY: 7,
                    textIsland: false, textShadow: false, textCapsuleColor: "#ffffff",
                    textCapsuleOpacity: 0.25, textCapsuleRadius: 14,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.4, fontBold: false, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: true, gaugeCol: 10, gaugeRow: 3, gaugeSpanX: 7, gaugeSpanY: 8,
                    gaugeIsland: true, gaugeShadow: true, gaugeCapsuleColor: "#20315a",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 22,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.02,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#5c6e88"
                }
            },
            "mod-3": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf5",
                    cardBorderColor: "#ffffff", cardBorderWidth: 1, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: true, iconCol: -2, iconRow: -2, iconSpanX: 8, iconSpanY: 9,
                    iconIsland: false, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.85, iconCapsuleRadius: 32,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 5, textRow: -1, textSpanX: 7, textSpanY: 6,
                    textIsland: false, textShadow: false, textCapsuleColor: "#ffffff",
                    textCapsuleOpacity: 0.25, textCapsuleRadius: 14,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.25, fontBold: true, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: true, gaugeCol: 10, gaugeRow: 3, gaugeSpanX: 7, gaugeSpanY: 8,
                    gaugeIsland: true, gaugeShadow: true, gaugeCapsuleColor: "#20315a",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 20,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.02,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#5c6e88"
                }
            },
            "mod-4": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf8",
                    cardBorderColor: "#145ab4", cardBorderWidth: 2.5, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: true, iconCol: -5, iconRow: -3, iconSpanX: 9, iconSpanY: 11,
                    iconIsland: true, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.95, iconCapsuleRadius: 50,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 4, textRow: -2, textSpanX: 9, textSpanY: 9,
                    textIsland: false, textShadow: false, textCapsuleColor: "#006fa6",
                    textCapsuleOpacity: 0.6, textCapsuleRadius: 50,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.45, fontBold: true, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: false, gaugeCol: -1, gaugeRow: -3, gaugeSpanX: 8, gaugeSpanY: 9,
                    gaugeIsland: false, gaugeShadow: true, gaugeCapsuleColor: "#20315a",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 20,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.02,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#5c6e88"
                }
            },
            "mod-5": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf5",
                    cardBorderColor: "#ffffff", cardBorderWidth: 1, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: false, iconCol: -2, iconRow: -2, iconSpanX: 8, iconSpanY: 9,
                    iconIsland: false, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.85, iconCapsuleRadius: 32,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 6, textRow: -1, textSpanX: 7, textSpanY: 6,
                    textIsland: false, textShadow: false, textCapsuleColor: "#ffffff",
                    textCapsuleOpacity: 0.25, textCapsuleRadius: 14,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.25, fontBold: true, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: true, gaugeCol: -1, gaugeRow: -3, gaugeSpanX: 8, gaugeSpanY: 9,
                    gaugeIsland: false, gaugeShadow: true, gaugeCapsuleColor: "#20315a",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 20,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.02,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#5c6e88"
                }
            },
            "mod-6": {
                card: {
                    cardRadius: 24, cardOpacity: 0.75, cardBgColor: "#e6ecf8",
                    cardBorderColor: "#145ab4", cardBorderWidth: 2.5, cardShadow: true,
                    enableBlur: true, speedUpdateInterval: 1000
                },
                iconBlock: {
                    iconVisible: true, iconCol: 0, iconRow: -4, iconSpanX: 4, iconSpanY: 5,
                    iconIsland: true, iconShadow: true, iconCapsuleColor: "#e2e8f0",
                    iconCapsuleOpacity: 0.95, iconCapsuleRadius: 50,
                    useSystemIconColor: false, customIconColor: "#145ab4"
                },
                textBlock: {
                    textVisible: true, textOrientation: 0, uploadFirst: true,
                    textCol: 4, textRow: -2, textSpanX: 9, textSpanY: 9,
                    textIsland: false, textShadow: false, textCapsuleColor: "#006fa6",
                    textCapsuleOpacity: 0.6, textCapsuleRadius: 50,
                    downloadPrefix: "▼", uploadPrefix: "▲",
                    downloadColor: "#1e293b", uploadColor: "#334155",
                    fontFamily: "Sans Serif", fontScale: 1.45, fontBold: true, textAlign: 0
                },
                gaugeBlock: {
                    gaugeVisible: true, gaugeCol: -6, gaugeRow: -3, gaugeSpanX: 9, gaugeSpanY: 9,
                    gaugeIsland: true, gaugeShadow: true, gaugeCapsuleColor: "#1f3055",
                    gaugeCapsuleOpacity: 0.9, gaugeCapsuleRadius: 24,
                    gaugeMaxMbps: 100, gaugeMinRatio: 0.02,
                    gaugeDownColor: "#0284c7", gaugeUpColor: "#8b5cf6", gaugeTrackColor: "#5c6e88"
                }
            }
        }

        const p = presets[presetKey]
        if (!p) return

        const cfg = plasmoid.configuration

        for (const kCard in p.card) cfg[kCard] = p.card[kCard]
        for (const kIcon in p.iconBlock) cfg[kIcon] = p.iconBlock[kIcon]
        for (const kText in p.textBlock) cfg[kText] = p.textBlock[kText]
        for (const kGauge in p.gaugeBlock) cfg[kGauge] = p.gaugeBlock[kGauge]

        cfg.layoutPreset = presetKey
        page.cfg_layoutPreset = presetKey
        page.cfg_cardRadius = p.card.cardRadius
        page.cfg_cardOpacity = p.card.cardOpacity
        page.cfg_cardBgColor = p.card.cardBgColor
        page.cfg_cardBorderColor = p.card.cardBorderColor
        page.cfg_cardBorderWidth = p.card.cardBorderWidth
        page.cfg_cardShadow = p.card.cardShadow
        page.cfg_enableBlur = p.card.enableBlur
        page.cfg_speedUpdateInterval = p.card.speedUpdateInterval
        presetCombo.currentIndex = page.presetIndexForKey(presetKey)
    }

    ColorDialog {
        id: bgColorDlg
        title: "Ana Kart Arka Plan Rengi"
        selectedColor: page.cfg_cardBgColor
        onAccepted: page.cfg_cardBgColor = selectedColor
    }

    ColorDialog {
        id: borderColorDlg
        title: "Ana Kart Kenarlık Rengi"
        selectedColor: page.cfg_cardBorderColor
        onAccepted: page.cfg_cardBorderColor = selectedColor
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: editModeCheck
            Kirigami.FormData.label: "Düzenleme Kipi:"
            text: "Blokları Sürükle ve Boyutlandır (12x8 Izgara)"
        }

        QQC2.ComboBox {
            id: presetCombo
            Kirigami.FormData.label: "Hazır Düzen Modu:"
            model: page.presetLabels
            currentIndex: page.presetIndexForKey(page.cfg_layoutPreset || plasmoid.configuration.layoutPreset)
            onActivated: function(index) {
                if (index >= 0 && index < page.presetKeys.length) {
                    page.applyPreset(page.presetKeys[index])
                }
            }
        }

        QQC2.CheckBox {
            id: autoThemeCheck
            Kirigami.FormData.label: "Sistem Teması:"
            text: "Koyu / Açık Temaya Göre Otomatik Renklendir"
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: ifaceCombo
            Kirigami.FormData.label: "İzlenen Ağ Arayüzü:"
            model: page.detectedInterfaces.map(iface => page.interfaceLabel(iface))
            onActivated: function(index) {
                if (index >= 0 && index < page.detectedInterfaces.length) {
                    page.cfg_networkInterface = page.detectedInterfaces[index]
                }
            }
        }

        QQC2.SpinBox {
            id: speedIntervalSpin
            Kirigami.FormData.label: "Ağ Hızı Güncelleme Sıklığı (ms):"
            from: 250; to: 10000; stepSize: 250
            editable: true
        }

        RowLayout {
            Kirigami.FormData.label: "Köşe Yuvarlama:"
            QQC2.Slider { id: radiusSlider; from: 0; to: 50; stepSize: 1 }
            QQC2.Label { text: Math.round(radiusSlider.value) + " px" }
        }

        RowLayout {
            Kirigami.FormData.label: "Arka Plan Şeffaflığı:"
            QQC2.Slider { id: opacitySlider; from: 0.0; to: 1.0; stepSize: 0.05 }
            QQC2.Label { text: Math.round(opacitySlider.value * 100) + "%" }
        }

        RowLayout {
            Kirigami.FormData.label: "Kenarlık Kalınlığı:"
            QQC2.Slider { id: borderSlider; from: 0.0; to: 6.0; stepSize: 0.5 }
            QQC2.Label { text: borderSlider.value.toFixed(1) + " px" }
        }

        QQC2.CheckBox {
            id: shadowCheck
            Kirigami.FormData.label: "Gölge:"
            text: "Kart ve Kapsül Gölgelerini Göster"
        }

        QQC2.CheckBox {
            id: blurSwitch
            Kirigami.FormData.label: "Efekt:"
            text: "Yumuşak Cam Parlaklığı / Gölgelendirme"
        }

        RowLayout {
            Kirigami.FormData.label: "Arka Plan Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: bgColorDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: page.cfg_cardBgColor; border.color: "#888" }
            QQC2.Label { text: page.cfg_cardBgColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            Kirigami.FormData.label: "Kenarlık Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: borderColorDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: page.cfg_cardBorderColor; border.color: "#888" }
            QQC2.Label { text: page.cfg_cardBorderColor.toString(); font.family: "Monospace" }
        }
    }
}
