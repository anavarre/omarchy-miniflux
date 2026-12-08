// Generated stub of shell/Ui/PanelKeyCatcher.qml, basecamp/omarchy@4.0.0.alpha.
// Member declarations only, for qmllint; nothing here runs.
import QtQuick
Item {
  property bool blocked: false
  property bool reorderable: false
  property bool reorderableSideways: false
  signal moveRequested(int dx, int dy)
  signal reorderRequested(int dy)
  signal reorderSidewaysRequested(int dx)
  signal activateRequested(int modifiers)
  signal returnRequested()
  signal closeRequested()
  signal deleteRequested()
  signal tabRequested(int direction)
  signal textKey(string text, int modifiers)
  property bool shiftHeld: false
}
