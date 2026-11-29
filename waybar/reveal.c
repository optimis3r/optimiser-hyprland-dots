#include <gtk/gtk.h>
#include <gtk-layer-shell.h>
#include <math.h>
#include <stdlib.h>

typedef struct {
    GtkWidget *widget;
    gint margin;
    guint timer;
    gint64 started;
    double fraction, from, target;
    gboolean reduced;
} Reveal;

__attribute__((constructor))
static void stop_preload_inheritance(void) {
    unsetenv("LD_PRELOAD");
}

static void paint(Reveal *reveal) {
    const int distance = MAX(44, gtk_widget_get_allocated_height(reveal->widget) + reveal->margin + 2);
    const double fraction = reveal->fraction;
    GtkWindow *window = GTK_WINDOW(reveal->widget);
    if (reveal->reduced) {
        gtk_widget_set_opacity(reveal->widget, fraction);
    } else {
        const int margin = reveal->margin - (int)lround((1.0 - fraction) * distance);
        if (gtk_layer_get_margin(window, GTK_LAYER_SHELL_EDGE_TOP) != margin) {
            gtk_layer_set_margin(window, GTK_LAYER_SHELL_EDGE_TOP, margin);
        }
        gtk_widget_set_opacity(reveal->widget, fraction > 0.0 ? 1.0 : 0.0);
    }
}

static gboolean advance(gpointer data) {
    Reveal *reveal = data;
    const double duration = reveal->reduced ? 105000.0 : 175000.0;
    const double elapsed = (g_get_monotonic_time() - reveal->started) / duration;
    const double t = CLAMP(elapsed, 0.0, 1.0);
    const double ease = 1.0 - (1.0 - t) * (1.0 - t) * (1.0 - t);
    reveal->fraction = reveal->from + (reveal->target - reveal->from) * ease;
    paint(reveal);
    GtkWindow *window = GTK_WINDOW(reveal->widget);
    if (t >= 1.0) {
        if (reveal->target > 0.0)
            gtk_layer_auto_exclusive_zone_enable(window);
        else
            gtk_layer_set_exclusive_zone(window, 0);
    }
    gtk_layer_try_force_commit(window);
    if (t < 1.0) return G_SOURCE_CONTINUE;
    reveal->timer = 0;
    return G_SOURCE_REMOVE;
}

static void dispose(gpointer data) {
    Reveal *reveal = data;
    if (reveal->timer) g_source_remove(reveal->timer);
    g_free(reveal);
}

void gtk_window_set_opacity(GtkWindow *window, double opacity) {
    GtkWidget *widget = GTK_WIDGET(window);
    if (!gtk_layer_is_layer_window(window) ||
        g_strcmp0(gtk_layer_get_namespace(window), "vesper-waybar") != 0 ||
        (opacity != 0.0 && opacity != 1.0)) {
        gtk_widget_set_opacity(widget, opacity);
        return;
    }

    Reveal *reveal = g_object_get_data(G_OBJECT(widget), "vesper-reveal");
    if (!reveal) {
        reveal = g_new0(Reveal, 1);
        reveal->widget = widget;
        reveal->margin = gtk_layer_get_margin(window, GTK_LAYER_SHELL_EDGE_TOP);
        reveal->reduced = g_strcmp0(g_getenv("VESPER_REDUCED_MOTION"), "1") == 0;
        reveal->fraction = opacity;
        g_object_set_data_full(G_OBJECT(widget), "vesper-reveal", reveal, dispose);
    }
    if (!gtk_widget_get_mapped(widget)) {
        reveal->fraction = opacity;
        paint(reveal);
        return;
    }
    if (reveal->fraction > 0.0 || opacity > 0.0)
        gtk_layer_set_exclusive_zone(window, gtk_widget_get_allocated_height(widget) + reveal->margin);
    reveal->from = reveal->fraction;
    reveal->target = opacity;
    reveal->started = g_get_monotonic_time();
    if (!reveal->timer) reveal->timer = g_timeout_add(8, advance, reveal);
}
