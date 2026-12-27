import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: textPage

    property alias cfg_textVisible: textVisibleCheck.checked
    property alias cfg_textOrientation: orientationCombo.currentIndex
    property alias cfg_uploadFirst: uploadFirstCheck.checked
    property alias cfg_speedUnit: speedUnitCombo.currentIndex
    property alias cfg_downloadPrefix: downPrefixField.text
    property alias cfg_uploadPrefix: upPrefixField.text
    property color cfg_downloadColor
    property color cfg_uploadColor
    property string cfg_fontFamily
    property alias cfg_fontScale: fontScaleSlider.value
    property alias cfg_fontBold: boldCheck.checked
    property alias cfg_textAlign: alignCombo.currentIndex
    property alias cfg_textIsland: textIslandCheck.checked
    property alias cfg_textShadow: textShadowCheck.checked
    property color cfg_textCapsuleColor
    property alias cfg_textCapsuleOpacity: textCapOpacitySlider.value
    property alias cfg_textCapsuleRadius: textCapRadiusSlider.value
    property alias cfg_textCol: colSpin.value
    property alias cfg_textRow: rowSpin.value
    property alias cfg_textSpanX: spanXSpin.value
    property alias cfg_textSpanY: spanYSpin.value

    readonly property var fontFamiliesModel: Qt.fontFamilies()

    function syncFontCombo() {
        const idx = fontFamiliesModel.indexOf(cfg_fontFamily)
        if (idx >= 0) {
            fontCombo.currentIndex = idx
        }
    }

    onCfg_fontFamilyChanged: syncFontCombo()
    Component.onCompleted: syncFontCombo()

    ColorDialog { id: downColorDlg; title: "İndirme Yazı Rengi"; selectedColor: textPage.cfg_downloadColor; onAccepted: textPage.cfg_downloadColor = selectedColor }
    ColorDialog { id: upColorDlg; title: "Yükleme Yazı Rengi"; selectedColor: textPage.cfg_uploadColor; onAccepted: textPage.cfg_uploadColor = selectedColor }
    ColorDialog { id: textCapColorDlg; title: "Metin Kapsül Rengi"; selectedColor: textPage.cfg_textCapsuleColor; onAccepted: textPage.cfg_textCapsuleColor = selectedColor }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: textVisibleCheck
            Kirigami.FormData.label: "Görünürlük:"
            text: "Hız Metinleri Bloğunu Göster"
        }

        QQC2.ComboBox {
            id: speedUnitCombo
            Kirigami.FormData.label: "Hız Birimi:"
            model: ["Byte/s (B/s, KB/s, MB/s)", "Bit/s (bps, Kbps, Mbps)"]
        }

        QQC2.ComboBox {
            id: orientationCombo
            Kirigami.FormData.label: "Metin Dizilimi:"
            model: ["Alt Alta", "Yan Yana"]
        }

        QQC2.CheckBox {
            id: uploadFirstCheck
            Kirigami.FormData.label: "Sıralama:"
            text: "Yüklemeyi Üste / Öne Al (Varsayılan: İndirme Üstte)"
        }

        QQC2.TextField {
            id: downPrefixField
            Kirigami.FormData.label: "İndirme Etiketi:"
            placeholderText: "Örn: ▼ veya İndirme:"
        }

        QQC2.TextField {
            id: upPrefixField
            Kirigami.FormData.label: "Yükleme Etiketi:"
            placeholderText: "Örn: ▲ veya Yükleme:"
        }

        RowLayout {
            Kirigami.FormData.label: "İndirme Yazı Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: downColorDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: textPage.cfg_downloadColor; border.color: "#888" }
            QQC2.Label { text: textPage.cfg_downloadColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            Kirigami.FormData.label: "Yükleme Yazı Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: upColorDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: textPage.cfg_uploadColor; border.color: "#888" }
            QQC2.Label { text: textPage.cfg_uploadColor.toString(); font.family: "Monospace" }
        }

        QQC2.ComboBox {
            id: fontCombo
            Kirigami.FormData.label: "Yazı Tipi (Font):"
            model: textPage.fontFamiliesModel
            onActivated: function(index) {
                if (index >= 0 && index < textPage.fontFamiliesModel.length) {
                    textPage.cfg_fontFamily = textPage.fontFamiliesModel[index]
                }
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Yazı Boyut Ölçeği:"
            QQC2.Slider { id: fontScaleSlider; from: 0.5; to: 2.5; stepSize: 0.05 }
            QQC2.Label { text: fontScaleSlider.value.toFixed(2) + "x" }
        }

        QQC2.CheckBox {
            id: boldCheck
            Kirigami.FormData.label: "Kalın Yazı:"
            text: "Metinleri Kalın Yap"
        }

        QQC2.ComboBox {
            id: alignCombo
            Kirigami.FormData.label: "Metin Hizalama:"
            model: ["Sola Hizalı", "Ortalanmış", "Sağa Hizalı"]
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Kapsül / Mini Ada" }

        QQC2.CheckBox { id: textIslandCheck; Kirigami.FormData.label: "Kapsül:"; text: "Metin Arkasında Kapsül Göster" }
        QQC2.CheckBox { id: textShadowCheck; visible: textIslandCheck.checked; Kirigami.FormData.label: "Kapsül Derinliği:"; text: "Bağımsız Kapsül Gölgesi" }

        RowLayout {
            visible: textIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Rengi:"
            QQC2.Button { text: "Seç"; icon.name: "color-picker"; onClicked: textCapColorDlg.open() }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: textPage.cfg_textCapsuleColor; border.color: "#888" }
            QQC2.Label { text: textPage.cfg_textCapsuleColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            visible: textIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Saydamlığı:"
            QQC2.Slider { id: textCapOpacitySlider; from: 0.05; to: 1.0; stepSize: 0.05 }
            QQC2.Label { text: Math.round(textCapOpacitySlider.value * 100) + "%" }
        }

        RowLayout {
            visible: textIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Yuvarlama:"
            QQC2.Slider { id: textCapRadiusSlider; from: 4; to: 50; stepSize: 2 }
            QQC2.Label { text: Math.round(textCapRadiusSlider.value) + " px" }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "12x8 Izgara Konumu" }

        QQC2.SpinBox { id: colSpin; Kirigami.FormData.label: "Sütun (Col):"; from: -12; to: 12 }
        QQC2.SpinBox { id: rowSpin; Kirigami.FormData.label: "Satır (Row):"; from: -8; to: 8 }
        QQC2.SpinBox { id: spanXSpin; Kirigami.FormData.label: "Genişlik (SpanX):"; from: 1; to: 24 }
        QQC2.SpinBox { id: spanYSpin; Kirigami.FormData.label: "Yükseklik (SpanY):"; from: 1; to: 16 }
    }
}
