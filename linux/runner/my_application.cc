#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  // The window's last unmaximized size and position, saved on quit.
  gint x, y, width, height;
  gboolean maximized;
  gboolean have_geometry;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

static gchar* window_state_path() {
  return g_build_filename(g_get_user_data_dir(), APPLICATION_ID,
                          "window_state.ini", nullptr);
}

static gboolean on_some_monitor(GdkDisplay* display, gint x, gint y, gint width) {
  // The middle of the title bar has to be on a monitor, so the window can be
  // grabbed and moved.
  gint px = x + width / 2, py = y + 20;
  for (gint i = 0; i < gdk_display_get_n_monitors(display); i++) {
    GdkRectangle r;
    gdk_monitor_get_geometry(gdk_display_get_monitor(display, i), &r);
    if (px >= r.x && px < r.x + r.width && py >= r.y && py < r.y + r.height) {
      return TRUE;
    }
  }
  return FALSE;
}

static void restore_window_state(GtkWindow* window) {
  g_autofree gchar* path = window_state_path();
  g_autoptr(GKeyFile) file = g_key_file_new();
  if (!g_key_file_load_from_file(file, path, G_KEY_FILE_NONE, nullptr)) return;

  g_autoptr(GError) error = nullptr;
  gint width = g_key_file_get_integer(file, "window", "width", &error);
  gint height = error ? 0 : g_key_file_get_integer(file, "window", "height", &error);
  if (error || width < 200 || height < 200) return;
  gtk_window_set_default_size(window, width, height);

  gint x = g_key_file_get_integer(file, "window", "x", &error);
  gint y = error ? 0 : g_key_file_get_integer(file, "window", "y", &error);
  if (!error && on_some_monitor(gtk_widget_get_display(GTK_WIDGET(window)), x, y, width)) {
    gtk_window_move(window, x, y);
  }

  if (g_key_file_get_boolean(file, "window", "maximized", nullptr)) {
    gtk_window_maximize(window);
  }
}

static void save_window_state(MyApplication* self) {
  if (!self->have_geometry) return;
  g_autoptr(GKeyFile) file = g_key_file_new();
  g_key_file_set_integer(file, "window", "x", self->x);
  g_key_file_set_integer(file, "window", "y", self->y);
  g_key_file_set_integer(file, "window", "width", self->width);
  g_key_file_set_integer(file, "window", "height", self->height);
  g_key_file_set_boolean(file, "window", "maximized", self->maximized);

  g_autofree gchar* path = window_state_path();
  g_autofree gchar* dir = g_path_get_dirname(path);
  g_mkdir_with_parents(dir, 0700);
  g_autoptr(GError) error = nullptr;
  if (!g_key_file_save_to_file(file, path, &error)) {
    g_warning("Could not save the window state: %s", error->message);
  }
}

static gboolean window_configure_cb(GtkWindow* window, GdkEvent* event,
                                    MyApplication* self) {
  if (!gtk_window_is_maximized(window)) {
    gtk_window_get_position(window, &self->x, &self->y);
    gtk_window_get_size(window, &self->width, &self->height);
    self->have_geometry = TRUE;
  }
  return FALSE;
}

static gboolean window_state_cb(GtkWindow* window, GdkEventWindowState* event,
                                MyApplication* self) {
  self->maximized = (event->new_window_state & GDK_WINDOW_STATE_MAXIMIZED) != 0;
  return FALSE;
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView *view)
{
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "MeshTrax");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "MeshTrax");
  }

  gtk_window_set_default_size(window, 1280, 720);
  restore_window_state(window);
  g_signal_connect(window, "configure-event", G_CALLBACK(window_configure_cb), self);
  g_signal_connect(window, "window-state-event", G_CALLBACK(window_state_cb), self);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(project, self->dart_entrypoint_arguments);
#ifdef GDK_WINDOWING_X11
  // Since Flutter 3.41, Dart runs on the GTK thread by default
  // (flutter/flutter#176759). There, every step of Dart's event loop waits
  // about 1 ms, and 5 to 6 ms under XWayland while frames are drawn. On its
  // own thread a step takes under 0.1 ms. With it, a clean close depends on
  // the _exit() in main.cc. Under Wayland Dart stays on the GTK thread: on
  // its own thread, a window resize freezes more often there
  // (flutter/flutter#196529).
  if (GDK_IS_X11_SCREEN(screen)) {
    fl_dart_project_set_ui_thread_policy(project, FL_UI_THREAD_POLICY_RUN_ON_SEPARATE_THREAD);
  }
#endif

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000 for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb), self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application, gchar*** arguments, int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
     g_warning("Failed to register: %s", error->message);
     *exit_status = 1;
     return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  //MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  save_window_state(MY_APPLICATION(application));
  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line = my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID,
                                     "flags", G_APPLICATION_NON_UNIQUE,
                                     nullptr));
}
