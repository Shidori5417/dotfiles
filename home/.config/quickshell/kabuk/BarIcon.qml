import QtQuick

// Bar'daki tıklanabilir ikon + isteğe bağlı yazı
Item {
    id: root

    property string glyph: ""
    property string label: ""
    property color tint: Theme.fg

    signal clicked(var mouse)
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Text {
            text: root.glyph
            color: area.containsMouse ? Theme.accent : root.tint
            font.family: Theme.mono
            font.pixelSize: 15
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.label !== ""
            text: root.label
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 13
            font.features: { "tnum": 1 }
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => root.clicked(mouse)
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    }
}
