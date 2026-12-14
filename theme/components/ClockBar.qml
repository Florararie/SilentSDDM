import QtQuick
import QtQuick.Window
import QtQuick.Layouts

// Floating clock pill on the login screen. It copies the Quickshell bar
// plate: same radius, plate colour and accent dot. Not part of upstream
// SilentSDDM, so it lives behind its own [LoginScreen.ClockBar] options.
Item {
    id: clockBar

    visible: Config.clockBarDisplay
    readonly property real s: Config.automaticScale(Screen.devicePixelRatio)

    width: content.implicitWidth + Config.clockBarPadding * s * 2
    height: Config.clockBarHeight * s

    Component.onCompleted: {
        anchors.horizontalCenter = undefined;
        anchors.verticalCenter = undefined;
        var m = Config.clockBarMargin * s;
        switch (Config.clockBarPosition) {
        case "top-left":
            anchors.left = parent.left;
            anchors.top = parent.top;
            anchors.leftMargin = m;
            anchors.topMargin = m;
            break;
        case "top-right":
            anchors.right = parent.right;
            anchors.top = parent.top;
            anchors.rightMargin = m;
            anchors.topMargin = m;
            break;
        case "bottom-left":
            anchors.left = parent.left;
            anchors.bottom = parent.bottom;
            anchors.leftMargin = m;
            anchors.bottomMargin = m;
            break;
        case "bottom-center":
            anchors.horizontalCenter = parent.horizontalCenter;
            anchors.bottom = parent.bottom;
            anchors.bottomMargin = m;
            break;
        case "bottom-right":
            anchors.right = parent.right;
            anchors.bottom = parent.bottom;
            anchors.rightMargin = m;
            anchors.bottomMargin = m;
            break;
        default: // top-center
            anchors.horizontalCenter = parent.horizontalCenter;
            anchors.top = parent.top;
            anchors.topMargin = m;
        }
    }

    // The pill copies the Quickshell bar plate: flat surface, hairline accent
    // border, and a soft sheen from the top edge down.
    Rectangle {
        anchors.fill: parent
        radius: Config.clockBarRadius * clockBar.s
        opacity: Config.clockBarBackgroundOpacity
        border.width: Config.clockBarBorderSize * clockBar.s
        border.color: Config.clockBarBorderColor
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: Qt.lighter(Config.clockBarBackgroundColor, 1.18)
            }
            // Middle stop keeps Qt on its textured gradient path, so the
            // sheen has no diagonal shading seam.
            GradientStop {
                position: 0.5
                color: Qt.lighter(Config.clockBarBackgroundColor, 1.09)
            }
            GradientStop {
                position: 1.0
                color: Config.clockBarBackgroundColor
            }
        }
    }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: Config.clockBarGap * clockBar.s

        Text {
            id: timeText
            color: Config.clockBarContentColor
            font.family: Config.clockBarFontFamily
            font.pixelSize: Math.max(8, Config.clockBarTimeSize * clockBar.s)
            font.weight: Font.DemiBold
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 4 * clockBar.s
            height: width
            radius: width / 2
            color: Config.clockBarAccentColor
        }

        Text {
            id: dateText
            color: Config.clockBarMutedColor
            font.family: Config.clockBarFontFamily
            font.pixelSize: Math.max(8, Config.clockBarDateSize * clockBar.s)
            font.weight: Font.Medium
        }
    }

    Timer {
        interval: 1000
        running: clockBar.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: clockBar.tick()
    }

    // Qt's own date/time formats, so the strings follow the system locale.
    function tick() {
        var now = new Date();
        timeText.text = Qt.formatDateTime(now, Config.clockBarTimeFormat);
        dateText.text = Qt.formatDateTime(now, Config.clockBarDateFormat);
    }
}
