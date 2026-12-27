import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: iconPage

    property alias cfg_iconVisible: iconVisibleCheck.checked
    property alias cfg_useSystemIconColor: sysColorCheck.checked
    property color cfg_customIconColor
    property alias cfg_iconIsland: iconIslandCheck.checked
    property alias cfg_iconShadow: iconShadowCheck.checked
    property color cfg_iconCapsuleColor
    property alias cfg_iconCapsuleOpacity: iconCapOpacitySlider.value
    property alias cfg_iconCapsuleRadius: iconCapRadiusSlider.value
    property alias cfg_iconCol: colSpin.value
    property alias cfg_iconRow: rowSpin.value
    property alias cfg_iconSpanX: spanXSpin.value
    property alias cfg_iconSpanY: spanYSpin.value

    ColorDialog {
        id: iconColorDlg
        title: "Özel İkon Rengi"
        selectedColor: iconPage.cfg_customIconColor
        onAccepted: iconPage.cfg_customIconColor = selectedColor
    }

    ColorDialog {
        id: iconCapColorDlg
        title: "İkon Kapsül Rengi"
        selectedColor: iconPage.cfg_iconCapsuleColor
        onAccepted: iconPage.cfg_iconCapsuleColor = selectedColor
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: iconVisibleCheck
            Kirigami.FormData.label: "Görünürlük:"
            text: "Ağ İkonu Bloğunu Göster"
        }

        QQC2.CheckBox {
            id: sysColorCheck
            Kirigami.FormData.label: "Renk Modu:"
            text: "Sistem Tema Rengini Kullan"
        }

        RowLayout {
            Kirigami.FormData.label: "Özel İkon Rengi:"
            enabled: !sysColorCheck.checked
            QQC2.Button {
                text: "Seç"
                icon.name: "color-picker"
                onClicked: iconColorDlg.open()
            }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: iconPage.cfg_customIconColor; border.color: "#888" }
            QQC2.Label { text: iconPage.cfg_customIconColor.toString(); font.family: "Monospace" }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Kapsül / Mini Ada" }

        QQC2.CheckBox {
            id: iconIslandCheck
            Kirigami.FormData.label: "Kapsül:"
            text: "İkon Arkasında Kapsül Göster"
        }

        QQC2.CheckBox {
            id: iconShadowCheck
            visible: iconIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Derinliği:"
            text: "Bağımsız Kapsül Gölgesi"
        }

        RowLayout {
            visible: iconIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Rengi:"
            QQC2.Button {
                text: "Seç"
                icon.name: "color-picker"
                onClicked: iconCapColorDlg.open()
            }
            Rectangle { implicitWidth: 24; implicitHeight: 24; radius: 4; color: iconPage.cfg_iconCapsuleColor; border.color: "#888" }
            QQC2.Label { text: iconPage.cfg_iconCapsuleColor.toString(); font.family: "Monospace" }
        }

        RowLayout {
            visible: iconIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Saydamlığı:"
            QQC2.Slider { id: iconCapOpacitySlider; from: 0.05; to: 1.0; stepSize: 0.05 }
            QQC2.Label { text: Math.round(iconCapOpacitySlider.value * 100) + "%" }
        }

        RowLayout {
            visible: iconIslandCheck.checked
            Kirigami.FormData.label: "Kapsül Yuvarlama:"
            QQC2.Slider { id: iconCapRadiusSlider; from: 4; to: 50; stepSize: 2 }
            QQC2.Label { text: Math.round(iconCapRadiusSlider.value) + " px" }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "12x8 Izgara Konumu" }

        QQC2.SpinBox { id: colSpin; Kirigami.FormData.label: "Sütun (Col):"; from: -12; to: 12 }
        QQC2.SpinBox { id: rowSpin; Kirigami.FormData.label: "Satır (Row):"; from: -8; to: 8 }
        QQC2.SpinBox { id: spanXSpin; Kirigami.FormData.label: "Genişlik (SpanX):"; from: 1; to: 24 }
        QQC2.SpinBox { id: spanYSpin; Kirigami.FormData.label: "Yükseklik (SpanY):"; from: 1; to: 16 }
    }
}
