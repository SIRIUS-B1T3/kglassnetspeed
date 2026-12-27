import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Ana Kart Görünümü"
        icon: "preferences-desktop-theme"
        source: "ConfigCard.qml"
    }
    ConfigCategory {
        name: "Ağ İkonu Bloğu"
        icon: "network-wireless"
        source: "ConfigIcon.qml"
    }
    ConfigCategory {
        name: "Hız Metinleri Bloğu"
        icon: "draw-text"
        source: "ConfigText.qml"
    }
    ConfigCategory {
        name: "Analog Gösterge"
        icon: "chronometer"
        source: "ConfigGauge.qml"
    }
    ConfigCategory {
        name: "İçe / Dışa Aktar"
        icon: "document-export"
        source: "ConfigJsonExport.qml"
    }
}
