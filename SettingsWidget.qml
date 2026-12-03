import QtQuick
import qs.Commons
import qs.Ui
import "Settings.js" as Settings

// Bar button with a popup that edits the overview's settings.
Panel {
  id: root

  moduleName: "pablopunk.workspace-overview"
  ipcTarget: "workspace-overview-settings"

  readonly property var values: Settings.normalize(root.settings)
  readonly property bool isVertical: values.orientation === "vertical"
  readonly property color foreground: bar ? bar.foreground : Color.foreground
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Applied locally first so the popup redraws on the click itself; the
  // shell.json write comes back through the bar as the same value.
  function persist(key, value) {
    var entry = { id: root.moduleName }
    for (var existing in root.settings) if (existing !== "id") entry[existing] = root.settings[existing]
    entry[key] = value
    root.settings = entry
    if (root.bar && root.bar.shell) root.bar.shell.updateEntryInline(root.moduleName, entry)
    previewTimer.restart()
  }

  // Show the overview once the new value has reached it.
  Timer {
    id: previewTimer
    interval: 150
    onTriggered: if (root.bar && root.bar.shell) root.bar.shell.summon(root.moduleName, "{}")
  }

  // One setting per line: label on the left, control on the right.
  component Line: Item {
    id: line
    property string label: ""
    default property alias control: holder.data
    width: parent ? parent.width : 0
    implicitHeight: Math.max(name.implicitHeight, holder.childrenRect.height)

    Text {
      id: name
      anchors.left: parent.left
      anchors.right: holder.left
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: line.label
      elide: Text.ElideRight
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
    }

    Item {
      id: holder
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      width: childrenRect.width
      height: childrenRect.height
    }
  }

  component Choice: Line {
    id: choice
    property alias options: group.options
    property alias value: group.value
    signal picked(string value)

    ButtonGroup {
      id: group
      spacing: Style.space(4)
      foreground: root.foreground
      fontFamily: root.fontFamily
      fontSize: Style.font.bodySmall
      onChanged: function(value) { choice.picked(value) }
    }
  }

  component Setting: Line {
    id: setting
    required property string key
    property int stepSize: 1

    NumberField {
      fieldWidth: Style.space(84)
      fontSize: Style.font.bodySmall
      foreground: root.foreground
      fontFamily: root.fontFamily
      from: Settings.LIMITS[setting.key][0]
      to: Settings.LIMITS[setting.key][1]
      stepSize: setting.stepSize
      value: root.values[setting.key]
      onModified: function(value) { root.persist(setting.key, value) }
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    // A tiny screen with the preview strip where the overview will appear.
    iconComponent: Component {
      Item {
        Rectangle {
          id: screenIcon
          anchors.centerIn: parent
          width: Math.round(button.iconSize)
          height: Math.round(width * 0.78)
          radius: Math.min(Style.cornerRadius, 2)
          color: "transparent"
          border.width: 1
          border.color: root.barForeground

          Column {
            visible: root.isVertical
            anchors.verticalCenter: parent.verticalCenter
            x: root.values.verticalSide === "left" ? 2 : parent.width - width - 2
            spacing: 1
            Repeater {
              model: 2
              Rectangle { width: 3; height: Math.floor((screenIcon.height - 5) / 2); color: root.barForeground }
            }
          }

          Row {
            visible: !root.isVertical
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - height - 2
            spacing: 1
            Repeater {
              model: 3
              Rectangle { width: Math.floor((screenIcon.width - 6) / 3); height: 3; color: root.barForeground }
            }
          }
        }
      }
    }
    onPressed: root.toggle()
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(260))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight, Style.space(560))

    content: PanelKeyCatcher {
      implicitHeight: column.implicitHeight
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: column
          width: parent.width
          spacing: Style.space(6)

          Choice {
            label: "Layout"
            options: [{ value: "horizontal", label: "Horizontal" }, { value: "vertical", label: "Vertical" }]
            value: root.values.orientation
            onPicked: function(value) { root.persist("orientation", value) }
          }

          Choice {
            visible: root.isVertical
            label: "Side"
            options: [{ value: "left", label: "Left" }, { value: "right", label: "Right" }]
            value: root.values.verticalSide
            onPicked: function(value) { root.persist("verticalSide", value) }
          }

          Line {
            label: "Show on mouse over"

            ToggleSwitch {
              cursorRing: false
              foreground: root.foreground
              checked: root.values.edgeEnabled
              onToggled: root.persist("edgeEnabled", !root.values.edgeEnabled)
            }
          }

          Setting { key: "duration"; label: "Stays open (ms)"; stepSize: 100 }
          Setting { key: "cardWidth"; label: "Preview width"; stepSize: 8 }
          Setting { key: "cardGap"; label: "Gap between previews"; stepSize: 2 }
          Setting {
            key: root.isVertical ? "sideMargin" : "panelMargin"
            label: "Distance from edge"
            stepSize: 4
          }
        }
      }
    }
  }
}
