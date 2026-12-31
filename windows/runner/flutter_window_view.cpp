// The view's side of FlutterWindow: what the engine is told of its window.
#include "flutter_window.h"

// Hiding the window hides only the top-level window. The engine counts the
// Flutter view's child window as visible until it is resized to nothing (as on
// a real minimize, which this app turns into hiding) or destroyed. So the app
// stayed "inactive" rather than "hidden" in the tray, and went on drawing
// frames, the animations included, for a window no one could see. The view's
// visibility is reported here as the engine's own handling of a window does.
void FlutterWindow::SetViewVisible(bool visible) {
  if (!flutter_controller_ || !flutter_controller_->view()) {
    return;
  }
  flutter_controller_->engine()->ProcessExternalWindowMessage(
      flutter_controller_->view()->GetNativeWindow(), WM_SHOWWINDOW,
      visible ? TRUE : FALSE, 0);
}
