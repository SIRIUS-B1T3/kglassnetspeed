import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: gaugePage

    property alias cfg_gaugeVisible: gaugeVisibleCheck.checked
    property double cfg_gaugeMaxMbps
    property alias cfg_gaugeMinRatio: minRatioSlider.value
    property color cfg_gaugeDownColor
    property color cfg_gaugeUpColor
    property color cfg_gaugeTrackColor
    property alias cfg_gaugeIsland: gaugeIslandCheck.checked
    property alias cfg_gaugeShadow: gaugeShadowCheck.checked
    property color cfg_gaugeCapsuleColor
    property alias cfg_gaugeCapsuleOpacity: gaugeCapOpacitySlider.value
    property alias cfg_gaugeCapsuleRadius: gaugeCapRadiusSlider.value
    property alias cfg_gaugeCol: colSpin.value
    property alias cfg_gaugeRow: rowSpin.value
    property alias cfg_gaugeSpanX: spanXSpin.value
    property alias cfg_gaugeSpanY: spanYSpin.value

    onCfg_gaugeMaxMbpsChanged: {
        const rounded = Math.round(cfg_gaugeMaxMbps)
        if (maxMbpsSpin.value !== rounded) {
            maxMbpsSpin.value = Math.max(maxMbpsSpin.from, Math.min(maxMbpsSpin.to, rounded))
        }
    }

    ColorDialog { id: downDlg; title: "İndirme Bar Rengi"; selectedColor: gaugePage.cfg_gaugeDownColor; onAccepted: gaugePage.cfg_gaugeDownColor = selectedColor }
    ColorDialog { id: upDlg; title: "Yükleme Bar Rengi"; selectedColor: gaugePage.cfg_gaugeUpColor; onAccepted: gaugePage.cfg_gaugeUpColor = selectedColor }
    ColorDialog { id: trackDlg; title: "Arka İz Rengi"; selectedColor: gaugePage.cfg_gaugeTrackColor; onAccepted: gaugePage.cfg_gaugeTrackColor = selectedColor }
    ColorDialog { id: capDlg; title: "Kadran Kapsül Rengi"; selectedColor: gaugePage.cfg_gaugeCapsuleColor; onAccepted: gaugePage.cfg_gaugeCapsuleColor = selectedColor }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: gaugeVisibleCheck
            Kirigami.FormData.label: "Görünürlük:"
            text: "Analog Yarım Daire Kadranı Göster"
        }

        QQC2.SpinBox {
            id: maxMbpsSpin
            Kirigami.FormData.label: "Maksimum Ölçek (Mbps):"
            from: 1; to: 10000; stepSize: 10
            editable: true
            onValueModified: gaugePage.cfg_gaugeMaxMbps = value
        }

        RowLayout {
            Kirigami.FormData.label: "Minimum Görünür Bar:"
            QQC2.Slider { id: minRatioSlider; from: 0.0; to: 0.30; stepSize: 0.02 }
            QQC2.Label { text: Math.round(minRatioSlider.value * 100) + "%" }
        }

        RowLayout {
            Kirigami.FormData.label: "İndirme Bar Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: downDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: gaugePage.cfg_gaugeDownColor; border.color: "#888" }
            QQC2.Label { text: gaugePage.cfg_gaugeDownColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            Kirigami.FormData.label: "Yükleme Bar Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: upDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: gaugePage.cfg_gaugeUpColor; border.color: "#888" }
            QQC2.Label { text: gaugePage.cfg_gaugeUpColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            Kirigami.FormData.label: "Arka İz Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: trackDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: gaugePage.cfg_gaugeTrackColor; border.color: "#888" }
            QQC2.Label { text: gaugePage.cfg_gaugeTrackColor.toString(); font.family: "Monospace" }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Kapsül / Mini Ada" }

        QQC2.CheckBox {
            id: gaugeIslandCheck
            Kirigami.FormData.label: "Kapsül:"
            text: "Kadran Arkasında Kapsül Göster"
        }

        QQC2.CheckBox {
            id: gaugeShadowCheck
            visible: gaugeIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Derinliği:"
            text: "Bağımsız Kapsül Gölgesi"
        }

        RowLayout {
            visible: gaugeIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: capDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: gaugePage.cfg_gaugeCapsuleColor; border.color: "#888" }
            QQC2.Label { text: gaugePage.cfg_gaugeCapsuleColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            visible: gaugeIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Saydamlığı:"
            QQC2.Slider { id: gaugeCapOpacitySlider; from: 0.05; to: 1.0; stepSize: 0.05 }
            QQC2.Label { text: Math.round(gaugeCapOpacitySlider.value * 100) + "%" }
        }

        RowLayout {
            visible: gaugeIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Yuvarlama:"
            QQC2.Slider { id: gaugeCapRadiusSlider; from: 4; to: 50; stepSize: 2 }
            QQC2.Label { text: Math.round(gaugeCapRadiusSlider.value) + " px" }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "12x8 Izgara Konumu" }

        QQC2.SpinBox { id: colSpin; Kirigami.FormData.label: "Sütun (Col):"; from: -12; to: 12 }
        QQC2.SpinBox { id: rowSpin; Kirigami.FormData.label: "Satır (Row):"; from: -8; to: 8 }
        QQC2.SpinBox { id: spanXSpin; Kirigami.FormData.label: "Genişlik (SpanX):"; from: 1; to: 24 }
        QQC2.SpinBox { id: spanYSpin; Kirigami.FormData.label: "Yükseklik (SpanY):"; from: 1; to: 16 }
    }
}
