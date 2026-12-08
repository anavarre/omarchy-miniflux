import QtQuick
import Quickshell
import qs.Ui
import "Model.js" as Model

BarWidget {
  id: root
  moduleName: "anavarre.miniflux"

  // Loader.item is typed QObject, so qmllint cannot see Panel.qml's members
  // through it; the forwarding below is checked on the panel side instead.
  // qmllint disable missing-property
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  // The plugin's Service.qml singleton, shared by every monitor's widget. The
  // host reassigns its service map as each service registers, and this lookup
  // reads through it, so the binding re-evaluates once the service exists.
  // Null under a bar that hands out no service.
  readonly property var service: root.bar && root.bar.shell
    && typeof root.bar.shell.serviceFor === "function"
    ? root.bar.shell.serviceFor(root.moduleName) : null
  // The service does the bookkeeping for what counts as new, since it owns the
  // entry list; the widget only paints the dot.
  readonly property bool hasNewEntries: root.service ? root.service.hasNewEntries === true : false
  readonly property bool newEntryIndicator: root.setting("newEntryIndicator", true) === true

  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function open(payloadJson) { if (panelLoader.item) panelLoader.item.open(payloadJson) }
  function close() { if (panelLoader.item) panelLoader.item.close() }
  function toggle() { if (panelLoader.item) panelLoader.item.toggle() }
  function closeForPopoutSwitch() { if (panelLoader.item) panelLoader.item.closeForPopoutSwitch() }
  // qmllint enable missing-property

  // The shell injects settings into widgets, not panels or services, so they
  // are handed down here — and again whenever the user changes one. What the
  // service fetches goes to the service; how the panel reads stays with it.
  // Every value is clamped on the way in, since shell.json is hand-editable.
  function injectService() {
    if (!root.service) return
    root.service.entryLimit = Model.clampEntryLimit(root.setting("entryLimit", 10))
    root.service.unreadOnly = root.setting("unreadOnly", true) === true
    root.service.refreshMinutes = Model.snapRefreshMinutes(root.setting("refreshMinutes", 30))
    root.service.feedIcons = root.setting("feedIcons", false) === true
    root.service.sortOrder = Model.knownSortOrder(root.setting("sortOrder", "newest"))
    root.service.groupByFeed = root.setting("groupByFeed", false) === true
  }

  // Writes through Loader.item too, so the same check is off for the same
  // reason; Panel.qml declares every property set here.
  // qmllint disable missing-property
  function injectPanel() {
    root.injectService()
    if (!panelLoader.item) return
    panelLoader.item.bar = root.bar
    panelLoader.item.anchorItem = button
    panelLoader.item.hostWidget = root
    panelLoader.item.service = root.service
    panelLoader.item.textSize = Model.knownTextSize(root.setting("textSize", "medium"))
    panelLoader.item.newEntryIndicator = root.newEntryIndicator
    panelLoader.item.saveButton = root.setting("saveButton", true) === true
    panelLoader.item.markReadButton = root.setting("markReadButton", true) === true
  }
  // qmllint enable missing-property

  // The panel's Settings section writes back through here: the widget owns the
  // shell.json entry, so the whole entry is rewritten with the one key changed.
  function saveSetting(name, value) {
    if (!root.bar || !root.bar.shell
        || typeof root.bar.shell.updateEntryInline !== "function") return
    var entry = { id: root.moduleName }
    for (let key in root.settings) if (key !== "id") entry[key] = root.settings[key]
    entry[name] = value
    root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  function saveEntryLimit(limit) { root.saveSetting("entryLimit", limit) }
  function saveRefreshMinutes(minutes) { root.saveSetting("refreshMinutes", minutes) }
  function saveTextSize(size) { root.saveSetting("textSize", size) }
  function saveNewEntryIndicator(on) { root.saveSetting("newEntryIndicator", on === true) }
  function saveSaveButton(on) { root.saveSetting("saveButton", on === true) }
  function saveMarkReadButton(on) { root.saveSetting("markReadButton", on === true) }
  function saveFeedIcons(on) { root.saveSetting("feedIcons", on === true) }
  function saveSortOrder(order) { root.saveSetting("sortOrder", Model.knownSortOrder(order)) }
  function saveGroupByFeed(on) { root.saveSetting("groupByFeed", on === true) }

  // On a left or right bar the widget spans the bar's thickness and stacks
  // along it; on a top or bottom bar it is the bar's height and as wide as the
  // glyph needs. vertical and barSize come from the BarWidget base.
  implicitWidth: root.vertical ? root.barSize : button.implicitWidth
  implicitHeight: root.vertical ? button.implicitHeight : root.barSize
  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()
  onServiceChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    // nf-md-rss (U+F09E)
    text: ""
    // The second line lists the clicks, since a middle-click refresh is not
    // something anyone would guess.
    tooltipText: (root.newEntryIndicator && root.hasNewEntries
      ? "Miniflux — new entries since you last looked"
      : root.setting("unreadOnly", true) === true
        ? "Miniflux — latest unread entries"
        : "Miniflux — latest entries")
      + "\nClick: open · Middle-click: refresh"
    onPressed: function(buttonCode) {
      if (buttonCode === Qt.LeftButton) root.toggle()
      // Refreshes without opening the panel; the service re-checks sign-in
      // instead when signed out, and folds a click during a fetch into one
      // follow-up, so repeated clicks cost at most one extra request.
      else if (buttonCode === Qt.MiddleButton && root.service) root.service.refresh()
    }

    // A dot on the glyph's upper right: enough to notice in passing, small
    // enough not to shift anything else on the bar. It is placed against the
    // painted glyph rather than the slot, so it sits on the same corner of the
    // icon whether the bar is horizontal or vertical. The RSS glyph is an icon
    // label, which reports no labelWidth, so its painted size is used instead.
    readonly property real glyphWidth: button.iconLabel ? button.iconPaintedWidth : button.labelWidth
    readonly property real glyphHeight: button.iconLabel && button.iconPaintedHeight > 0
      ? button.iconPaintedHeight : button.fontSize

    Rectangle {
      id: newDot
      visible: root.newEntryIndicator && root.hasNewEntries
      width: Math.max(4, Math.round(button.fontSize * 0.34))
      height: width
      radius: width / 2
      color: button.activeColor
      z: 1
      anchors.horizontalCenter: button.horizontalCenter
      anchors.verticalCenter: button.verticalCenter
      // Kept inside the slot, so on a narrow vertical bar the dot never pokes
      // past the bar's edge.
      anchors.horizontalCenterOffset: Math.min(Math.round(button.glyphWidth / 2),
        Math.floor((button.width - width) / 2))
      anchors.verticalCenterOffset: -Math.min(Math.round(button.glyphHeight * 0.42),
        Math.floor((button.height - height) / 2))
    }
  }
}
