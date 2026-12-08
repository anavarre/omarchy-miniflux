// Generated stub of shell/Ui/KeyboardPanel.qml, basecamp/omarchy@4.0.0.alpha.
// Member declarations only, for qmllint; nothing here runs.
import QtQuick
Item {
  property Item anchorItem: null
  property var bar: null
  property var owner: null
  property int margin: 0
  property int padding: 0
  property int contentWidth: 0
  property int contentHeight: 0
  property real drawnHeight: 0
  property bool heightLive: false
  property var borderSpec: null
  property bool centerOnBar: false
  property bool open: false
  property int gap: 0
  property bool popoutSwitching: false
  property bool popoutSwitchClosing: false
  property bool focusPrimed: false
  property bool yielding: false
  property Item focusTarget: null
  property var contentItem: null
  property var content: null
  property bool contentRequested: false
  readonly property Item loadedContent: null
  readonly property real loadedContentHeight: 0
  function ensureContent() {}
  readonly property var coordinatorKey: null
  readonly property var anchorWindow: null
  readonly property string barPos: ""
  function close() {}
  function beginFocusPrime() {}
  readonly property real _barStripSize: 0
  readonly property point anchorScreenPos: null
  readonly property real anchorW: 0
  readonly property real anchorH: 0
  readonly property real screenW: 0
  readonly property real screenH: 0
  readonly property real availableCardWidth: 0
  readonly property real availableCardHeight: 0
  readonly property real verticalContentInset: 0
  function fittedContentWidth(width, cap) {}
  function fittedContentHeight(implicitHeight, cap) {}
  function cappedContentHeight(height) {}
  readonly property real barThickness: 0
  readonly property real barW: 0
  readonly property real barH: 0
  readonly property point cardOrigin: null
  readonly property point growOrigin: null
  readonly property rect cardTarget: null
  function publishCard() {}
  readonly property bool takingOver: false
  property rect morphFrom: null
  property real morph: 0
  function morphFromLastCard() {}
  function morphed(from, to) {}
}
