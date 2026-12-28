#include "window_position.h"

#include <glib.h>
#include <gdk/gdk.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif
#include <algorithm>
#include <fstream>
#include <string>

namespace {

std::string ConfigPath() {
  return std::string(g_get_user_config_dir()) + "/defyx/window_position.conf";
}

void SavePosition(GtkWindow* window) {
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(window));
  if (!GDK_IS_DISPLAY(display) ||
#ifdef GDK_WINDOWING_X11
      !GDK_IS_X11_DISPLAY(display)
#else
      true
#endif
  ) {
    return;
  }
  int x = 0, y = 0;
G_GNUC_BEGIN_IGNORE_DEPRECATIONS
  gtk_window_get_position(window, &x, &y);
G_GNUC_END_IGNORE_DEPRECATIONS
  std::string config_dir =
      std::string(g_get_user_config_dir()) + "/defyx";
  g_mkdir_with_parents(config_dir.c_str(), 0700);
  std::ofstream file(ConfigPath());
  if (file) file << "x=" << x << "\ny=" << y << "\n";
}

gboolean ConfigureEvent(GtkWidget* widget, GdkEventConfigure*,
                        gpointer) {
  if (!gtk_widget_get_mapped(widget) ||
      !g_object_get_data(G_OBJECT(widget), "defyx-position-restored")) {
    return FALSE;
  }
  SavePosition(GTK_WINDOW(widget));
  return FALSE;
}

bool ReadPosition(int* x, int* y) {
  std::ifstream file(ConfigPath());
  if (!file) return false;
  bool found_x = false;
  bool found_y = false;
  std::string line;
  while (std::getline(file, line)) {
    try {
      if (line.rfind("x=", 0) == 0) {
        *x = std::stoi(line.substr(2));
        found_x = true;
      }
      if (line.rfind("y=", 0) == 0) {
        *y = std::stoi(line.substr(2));
        found_y = true;
      }
    } catch (...) {
      return false;
    }
  }
  return found_x && found_y;
}

bool IsVisibleOnAnyMonitor(GtkWindow* window, int x, int y) {
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(window));
  for (int i = 0; i < gdk_display_get_n_monitors(display); ++i) {
    GdkMonitor* monitor = gdk_display_get_monitor(display, i);
    GdkRectangle monitor_geometry{};
    gdk_monitor_get_workarea(monitor, &monitor_geometry);
    const int left = std::max(x, monitor_geometry.x);
    const int top = std::max(y, monitor_geometry.y);
    const int right =
        std::min(x + 400, monitor_geometry.x + monitor_geometry.width);
    const int bottom =
        std::min(y + 700, monitor_geometry.y + monitor_geometry.height);
    if (y < monitor_geometry.y || y >= monitor_geometry.y + monitor_geometry.height) {
      continue;
    }
    if (right - left >= 100 && bottom - top >= 100) return true;
  }
  return false;
}

void RestoreSavedPosition(GtkWindow* window) {
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(window));
  if (!GDK_IS_DISPLAY(display) ||
#ifdef GDK_WINDOWING_X11
      !GDK_IS_X11_DISPLAY(display)
#else
      true
#endif
  ) {
    gtk_window_set_position(window, GTK_WIN_POS_CENTER);
    return;
  }
  int x = 0, y = 0;
  if (!ReadPosition(&x, &y) || !IsVisibleOnAnyMonitor(window, x, y)) {
    gtk_window_set_position(window, GTK_WIN_POS_CENTER);
  } else {
    gtk_window_move(window, x, y);
  }
}

gboolean RestoreIdle(gpointer data) {
  GtkWindow* window = GTK_WINDOW(data);
  RestoreSavedPosition(window);
  g_object_set_data(G_OBJECT(window), "defyx-position-restored",
                    GINT_TO_POINTER(TRUE));
  g_object_unref(window);
  return G_SOURCE_REMOVE;
}

}  // namespace

void SetupWindowPosition(GtkWindow* window) {
  g_signal_connect(window, "configure-event", G_CALLBACK(ConfigureEvent),
                   nullptr);
  g_object_ref(window);
  g_idle_add(RestoreIdle, window);
}

void PresentWindowAtSavedPosition(GtkWindow* window) {
  RestoreSavedPosition(window);
  gtk_window_present(window);
}
