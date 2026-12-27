import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: exportPage

    function buildConfigJson() {
        const cfg = plasmoid.configuration
        const data = {
            card: {
                layoutPreset: String(cfg.layoutPreset || "mod-1"),
                autoTheme: Boolean(cfg.autoTheme),
                cardRadius: Number(cfg.cardRadius),
                cardOpacity: Number(Number(cfg.cardOpacity).toFixed(2)),
                cardBgColor: String(cfg.cardBgColor),
                cardBorderColor: String(cfg.cardBorderColor),
                cardBorderWidth: Number(cfg.cardBorderWidth),
                cardShadow: Boolean(cfg.cardShadow),
                enableBlur: Boolean(cfg.enableBlur),
                speedUpdateInterval: Number(cfg.speedUpdateInterval),
                networkInterface: String(cfg.networkInterface || "auto")
            },
            iconBlock: {
                iconVisible: Boolean(cfg.iconVisible),
                iconCol: Number(cfg.iconCol),
                iconRow: Number(cfg.iconRow),
                iconSpanX: Number(cfg.iconSpanX),
                iconSpanY: Number(cfg.iconSpanY),
                iconIsland: Boolean(cfg.iconIsland),
                iconShadow: Boolean(cfg.iconShadow),
                iconCapsuleColor: String(cfg.iconCapsuleColor),
                iconCapsuleOpacity: Number(Number(cfg.iconCapsuleOpacity).toFixed(2)),
                iconCapsuleRadius: Number(cfg.iconCapsuleRadius),
                useSystemIconColor: Boolean(cfg.useSystemIconColor),
                customIconColor: String(cfg.customIconColor)
            },
            textBlock: {
                textVisible: Boolean(cfg.textVisible),
                textOrientation: Number(cfg.textOrientation),
                uploadFirst: Boolean(cfg.uploadFirst),
                speedUnit: Number(cfg.speedUnit),
                textCol: Number(cfg.textCol),
                textRow: Number(cfg.textRow),
                textSpanX: Number(cfg.textSpanX),
                textSpanY: Number(cfg.textSpanY),
                textIsland: Boolean(cfg.textIsland),
                textShadow: Boolean(cfg.textShadow),
                textCapsuleColor: String(cfg.textCapsuleColor),
                textCapsuleOpacity: Number(Number(cfg.textCapsuleOpacity).toFixed(2)),
                textCapsuleRadius: Number(cfg.textCapsuleRadius),
                downloadPrefix: String(cfg.downloadPrefix),
                uploadPrefix: String(cfg.uploadPrefix),
                downloadColor: String(cfg.downloadColor),
                uploadColor: String(cfg.uploadColor),
                fontFamily: String(cfg.fontFamily),
                fontScale: Number(Number(cfg.fontScale).toFixed(2)),
                fontBold: Boolean(cfg.fontBold),
                textAlign: Number(cfg.textAlign)
            },
            gaugeBlock: {
                gaugeVisible: Boolean(cfg.gaugeVisible),
                gaugeCol: Number(cfg.gaugeCol),
                gaugeRow: Number(cfg.gaugeRow),
                gaugeSpanX: Number(cfg.gaugeSpanX),
                gaugeSpanY: Number(cfg.gaugeSpanY),
                gaugeIsland: Boolean(cfg.gaugeIsland),
                gaugeShadow: Boolean(cfg.gaugeShadow),
                gaugeCapsuleColor: String(cfg.gaugeCapsuleColor),
                gaugeCapsuleOpacity: Number(Number(cfg.gaugeCapsuleOpacity).toFixed(2)),
                gaugeCapsuleRadius: Number(cfg.gaugeCapsuleRadius),
                gaugeMaxMbps: Number(cfg.gaugeMaxMbps),
                gaugeMinRatio: Number(Number(cfg.gaugeMinRatio).toFixed(2)),
                gaugeDownColor: String(cfg.gaugeDownColor),
                gaugeUpColor: String(cfg.gaugeUpColor),
                gaugeTrackColor: String(cfg.gaugeTrackColor)
            }
        }
        return JSON.stringify(data, null, 2)
    }

    function applyConfigJson(rawText) {
        try {
            const parsed = JSON.parse(rawText)
            if (!parsed || typeof parsed !== "object") {
                showStatus("Geçersiz JSON yapısı.", Kirigami.MessageType.Error)
                return
            }

            const allowedKeys = {
                card: ["layoutPreset", "autoTheme", "cardRadius", "cardOpacity", "cardBgColor", "cardBorderColor", "cardBorderWidth", "cardShadow", "enableBlur", "speedUpdateInterval", "networkInterface"],
                iconBlock: ["iconVisible", "iconCol", "iconRow", "iconSpanX", "iconSpanY", "iconIsland", "iconShadow", "iconCapsuleColor", "iconCapsuleOpacity", "iconCapsuleRadius", "useSystemIconColor", "customIconColor"],
                textBlock: ["textVisible", "textOrientation", "uploadFirst", "speedUnit", "textCol", "textRow", "textSpanX", "textSpanY", "textIsland", "textShadow", "textCapsuleColor", "textCapsuleOpacity", "textCapsuleRadius", "downloadPrefix", "uploadPrefix", "downloadColor", "uploadColor", "fontFamily", "fontScale", "fontBold", "textAlign"],
                gaugeBlock: ["gaugeVisible", "gaugeCol", "gaugeRow", "gaugeSpanX", "gaugeSpanY", "gaugeIsland", "gaugeShadow", "gaugeCapsuleColor", "gaugeCapsuleOpacity", "gaugeCapsuleRadius", "gaugeMaxMbps", "gaugeMinRatio", "gaugeDownColor", "gaugeUpColor", "gaugeTrackColor"]
            }

            const cfg = plasmoid.configuration
            let appliedCount = 0

            for (const section in allowedKeys) {
                if (!parsed[section] || typeof parsed[section] !== "object") continue
                const keys = allowedKeys[section]
                for (let i = 0; i < keys.length; i++) {
                    const key = keys[i]
                    if (parsed[section][key] !== undefined) {
                        cfg[key] = parsed[section][key]
                        appliedCount++
                    }
                }
            }

            if (appliedCount === 0) {
                showStatus("JSON içinde tanınan hiçbir ayar anahtarı bulunamadı.", Kirigami.MessageType.Warning)
                return
            }

            jsonArea.text = buildConfigJson()
            showStatus(appliedCount + " ayar başarıyla içe aktarıldı ve uygulandı.", Kirigami.MessageType.Positive)
        } catch (e) {
            showStatus("JSON ayrıştırma hatası: " + e.message, Kirigami.MessageType.Error)
        }
    }

    function showStatus(msg, msgType) {
        statusBanner.text = msg
        statusBanner.type = msgType
        statusBanner.visible = true
    }

    Component.onCompleted: {
        jsonArea.text = buildConfigJson()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Kirigami.InlineMessage {
            id: statusBanner
            Layout.fillWidth: true
            visible: false
            showCloseButton: true
        }

        RowLayout {
            Layout.fillWidth: true

            QQC2.Label {
                text: "Yapılandırma Yedekleme (JSON)"
                font.bold: true
                Layout.fillWidth: true
            }

            QQC2.Button {
                text: "Yenile"
                icon.name: "view-refresh"
                onClicked: {
                    jsonArea.text = exportPage.buildConfigJson()
                    exportPage.showStatus("Mevcut ayarlar yenilendi.", Kirigami.MessageType.Information)
                }
            }

            QQC2.Button {
                text: "Kopyala"
                icon.name: "edit-copy"
                onClicked: {
                    jsonArea.text = exportPage.buildConfigJson()
                    jsonArea.selectAll()
                    jsonArea.copy()
                    exportPage.showStatus("Yapılandırma panoya kopyalandı.", Kirigami.MessageType.Positive)
                }
            }

            QQC2.Button {
                text: "İçe Aktar"
                icon.name: "document-import"
                onClicked: exportPage.applyConfigJson(jsonArea.text)
            }
        }

        QQC2.Label {
            text: "Mevcut görünüm ayarlarınızı JSON olarak kopyalayıp yedekleyebilir veya başka bir tema JSON'unu buraya yapıştırıp 'İçe Aktar' diyerek anında uygulayabilirsiniz."
            wrapMode: Text.WordWrap
            font.pixelSize: 11
            opacity: 0.8
            Layout.fillWidth: true
        }

        QQC2.ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true

            QQC2.TextArea {
                id: jsonArea
                readOnly: false
                selectByMouse: true
                font.family: "Monospace"
                font.pixelSize: 11
                wrapMode: TextEdit.NoWrap
            }
        }
    }
}
