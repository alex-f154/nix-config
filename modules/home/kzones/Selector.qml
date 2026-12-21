// Patched copy of KZones 0.9.2 components/Selector.qml (layout picker at the top edge).
// Change: layouts are shown in two rows. A layout with "row": 2 goes into the second row,
// everything else (default 1) into the first row. Each layout keeps its global index, so
// the hover and shortcut logic in main.qml still works.
import QtQuick

import "../components" as Components

Item {
    id: selector

    property var config
    property int currentLayout
    property int highlightedZone

    property bool expanded: false
    property bool near: false
    property bool animating: false

    property alias repeater: repeater

    // size of one layout preview and the gap between previews (same as before: 130 x 70, gap 15)
    readonly property int cellWidth: 130
    readonly property int cellHeight: 70
    readonly property int gap: 15

    // row (1 = top, 2 = second) of a layout, by global index
    function rowOf(index) {
        return config.layouts[index].row || 1;
    }

    // column of a layout inside its row: how many earlier layouts share its row
    function columnOf(index) {
        let column = 0;
        for (let i = 0; i < index; i++) {
            if (rowOf(i) === rowOf(index)) column++;
        }
        return column;
    }

    // number of rows: highest row number used
    function rowCount() {
        let rows = 1;
        // config.layouts is empty until main.qml has loaded the config: count nothing then
        for (let i = 0; i < (config.layouts || []).length; i++) {
            rows = Math.max(rows, rowOf(i));
        }
        return rows;
    }

    // widest row: how many previews fit side by side
    function columnCount() {
        const perRow = {};
        let widest = 0;
        for (let i = 0; i < (config.layouts || []).length; i++) {
            const row = rowOf(i);
            perRow[row] = (perRow[row] || 0) + 1;
            widest = Math.max(widest, perRow[row]);
        }
        return widest;
    }

    visible: false
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: expanded ? 0 : (near ? -height + 30 : -height)

    Behavior on anchors.topMargin {
        NumberAnimation {
            duration: 150
            onRunningChanged: {
                if (!running) selector.visible = true;
                selector.animating = running;
            }
        }
    }

    width: background.width + 30
    height: background.height + 40

    Rectangle {
        id: background

        width: selector.columnCount() * (selector.cellWidth + selector.gap) + selector.gap
        height: selector.rowCount() * (selector.cellHeight + selector.gap) + selector.gap
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 15
        color: colorHelper.backgroundColor
        radius: 10
        border.color: colorHelper.getBorderColor(color)
        border.width: 1

        Repeater {
            id: repeater

            model: config.layouts

            Components.Indicator {
                x: selector.gap + selector.columnOf(index) * (selector.cellWidth + selector.gap)
                y: selector.gap + (selector.rowOf(index) - 1) * (selector.cellHeight + selector.gap)
                width: selector.cellWidth
                height: selector.cellHeight
                zones: modelData.zones
                activeZone: (currentLayout == index) ? highlightedZone : -1
                hovering: (currentLayout == index)
            }
        }
    }

    Components.Shadow {
        target: background
        visible: true
    }

    Components.ColorHelper {
        id: colorHelper
    }
}
