import QtQuick
import org.kde.kwin
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

// Snap Assist: when a window fills one half of the screen, the other half shows the open
// windows. Click one (or pick it with the arrow keys and Enter) and it takes the free half.
// Escape, a click outside the list or the timeout closes the picker without moving anything.
PlasmaCore.Dialog {
    id: root

    // which half a window fills; the values are only used inside this script
    readonly property int tileLeft: 1
    readonly property int tileRight: 2

    // the scripting API has no quickTileMode property, so a half is read from the geometry:
    // full height, half width, flush with the left or right edge. Pixels of slack for rounding.
    readonly property int tolerance: 10

    property var candidates: []        // windows that can fill the free half
    property var freeRect: null        // the free half in global coordinates
    property int highlighted: 0        // row selected with the keyboard
    property var pendingClient: null   // window whose geometry just changed

    title: "Snap Assist"
    location: PlasmaCore.Types.Desktop
    type: PlasmaCore.Dialog.OnScreenDisplay
    backgroundHints: PlasmaCore.Types.NoBackground
    flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
    visible: false
    outputOnly: true

    Component.onCompleted: {
        for (let i = 0; i < Workspace.stackingOrder.length; i++) {
            watch(Workspace.stackingOrder[i]);
        }
    }

    function watch(client) {
        client.onFrameGeometryChanged.connect(function () {
            root.pendingClient = client;
            tileCheck.restart();
        });
    }

    function workArea(client) {
        return Workspace.clientArea(KWin.MaximizeArea, client.output, Workspace.currentDesktop);
    }

    // tileLeft, tileRight, or 0 when the window does not fill exactly one half
    function halfOf(client) {
        const area = workArea(client);
        const leftWidth = Math.floor(area.width / 2);
        const g = client.frameGeometry;
        if (Math.abs(g.height - area.height) > tolerance) return 0;
        if (Math.abs(g.width - leftWidth) <= tolerance && Math.abs(g.x - area.x) <= tolerance) return tileLeft;
        if (Math.abs(g.width - (area.width - leftWidth)) <= tolerance && Math.abs(g.x - (area.x + leftWidth)) <= tolerance) return tileRight;
        return 0;
    }

    function checkTile(client) {
        if (!client || !client.normalWindow || client.minimized) return;

        // quarters, maximised and free-floating windows are left alone
        const side = halfOf(client);
        if (side === 0) return;

        const freeSide = side === tileLeft ? tileRight : tileLeft;
        const area = workArea(client);
        const leftWidth = Math.floor(area.width / 2);
        const free = freeSide === tileLeft
            ? Qt.rect(area.x, area.y, leftWidth, area.height)
            : Qt.rect(area.x + leftWidth, area.y, area.width - leftWidth, area.height);

        // windows that could fill the free half; stop if another window already fills it
        const found = [];
        for (let i = 0; i < Workspace.stackingOrder.length; i++) {
            const w = Workspace.stackingOrder[i];
            if (w === client || !sameOutputAndDesktop(w, client)) continue;
            if (!w.normalWindow || !w.resizeable || w.minimized || w.skipTaskbar) continue;
            const wSide = halfOf(w);
            if (wSide === freeSide) return;
            if (wSide === 0) found.unshift(w);   // stacking order runs bottom to top: newest first
        }
        if (found.length === 0) return;

        candidates = found;
        freeRect = free;
        highlighted = 0;
        showPicker();
        timeout.restart();
        content.forceActiveFocus();
    }

    function sameOutputAndDesktop(w, client) {
        if (w.output !== client.output) return false;
        if (w.onAllDesktops || client.onAllDesktops) return true;
        for (let i = 0; i < w.desktops.length; i++) {
            for (let j = 0; j < client.desktops.length; j++) {
                if (w.desktops[i] === client.desktops[j]) return true;
            }
        }
        return false;
    }

    // size the dialog to the virtual screen, then show it. KZones does the same: a width and
    // height binding alone leaves the dialog without size, so nothing is drawn.
    function showPicker() {
        setWidth(Workspace.virtualScreenSize.width);
        setHeight(Workspace.virtualScreenSize.height);
        visible = true;
    }

    function pick(index) {
        const target = candidates[index];
        if (target) {
            target.frameGeometry = freeRect;
            Workspace.activeWindow = target;
        }
        closePicker();
    }

    function closePicker() {
        timeout.stop();
        visible = false;
        candidates = [];
        freeRect = null;
    }

    // everything sits in one Item the size of the dialog, as KZones does; anchors need an Item parent
    Item {
        id: mainItem
        width: root.width
        height: root.height

        // Timers and Connections are not Items: they must sit inside this Item, because the
        // dialog's default child property only takes Items ("Cannot assign object of type Timer")

        // close the picker after 10 s without a choice
        Timer {
            id: timeout
            interval: 10000
            onTriggered: root.closePicker()
        }

        // a window's geometry changes while it moves and after KWin tiles it: check shortly after
        Timer {
            id: tileCheck
            interval: 150
            onTriggered: root.checkTile(root.pendingClient)
        }

        // watch windows that exist now and windows opened later
        Connections {
            target: Workspace

            function onWindowAdded(client) {
                root.watch(client);
            }
        }

        // a click outside the list closes the picker
        MouseArea {
            anchors.fill: parent
            onClicked: root.closePicker()
        }

        // keyboard input for the picker
        Item {
            id: content
            anchors.fill: parent
            focus: true

            Keys.onPressed: function (event) {
                if (event.key === Qt.Key_Escape) {
                    root.closePicker();
                } else if (event.key === Qt.Key_Down) {
                    root.highlighted = Math.min(root.highlighted + 1, root.candidates.length - 1);
                } else if (event.key === Qt.Key_Up) {
                    root.highlighted = Math.max(root.highlighted - 1, 0);
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    root.pick(root.highlighted);
                } else {
                    return;
                }
                event.accepted = true;
            }
        }

        // the free half: a list of the open windows
        Rectangle {
            id: panel
            x: root.freeRect ? root.freeRect.x : 0
            y: root.freeRect ? root.freeRect.y : 0
            width: root.freeRect ? root.freeRect.width : 0
            height: root.freeRect ? root.freeRect.height : 0
            color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.92)
            visible: root.visible

            // clicks on the empty part of the half do not reach the closing MouseArea
            MouseArea {
                anchors.fill: parent
            }

            ListView {
                id: list
                anchors.fill: parent
                anchors.margins: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.smallSpacing
                model: root.candidates
                clip: true

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    width: list.width
                    height: Kirigami.Units.gridUnit * 3
                    radius: Kirigami.Units.cornerRadius
                    color: index === root.highlighted ? Kirigami.Theme.highlightColor : "transparent"

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: Kirigami.Units.largeSpacing
                        spacing: 0

                        Text {
                            width: parent.width
                            text: modelData.caption
                            elide: Text.ElideRight
                            font.bold: true
                            color: index === root.highlighted ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        }
                        Text {
                            width: parent.width
                            text: modelData.resourceClass
                            elide: Text.ElideRight
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            color: index === root.highlighted ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.disabledTextColor
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: root.highlighted = index
                        onClicked: root.pick(index)
                    }
                }
            }
        }
    }
}
