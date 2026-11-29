/* Capture the compositor's workspace scene, without switching workspaces. */
#define _GNU_SOURCE
#include <glib.h>
#include <png.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <wayland-client.h>

#include "ext-workspace-v1.h"
#include "ext-image-capture-source-v1.h"
#include "ext-image-copy-capture-v1.h"
#include "hyprland-workspace-image-capture-source-v1.h"

enum { MAX_WORKSPACES = 10, PREVIEW_WIDTH = 460, PREVIEW_HEIGHT = 320 };

struct connection {
    struct wl_shm *shm;
    struct ext_workspace_manager_v1 *workspaces;
    struct hyprland_workspace_image_capture_source_manager_v1 *sources;
    struct ext_image_copy_capture_manager_v1 *copies;
};

struct workspace {
    struct ext_workspace_handle_v1 *handle;
    struct workspace *next;
    int number;
};

struct capture {
    struct connection *connection;
    struct ext_image_copy_capture_session_v1 *session;
    struct ext_image_copy_capture_frame_v1 *frame;
    struct wl_buffer *buffer;
    uint8_t *data;
    size_t size;
    uint32_t width, height, format, transform;
    bool has_format, done, ready;
};

static void ignore_group(void *data, struct ext_workspace_manager_v1 *manager,
                         struct ext_workspace_group_handle_v1 *group) {
    ext_workspace_group_handle_v1_destroy(group);
}

static void ignore_manager_event(void *data, struct ext_workspace_manager_v1 *manager) {}
static void ignore_string(void *data, struct ext_workspace_handle_v1 *handle, const char *value) {}
static void ignore_uint(void *data, struct ext_workspace_handle_v1 *handle, uint32_t value) {}

static void workspace_coordinates(void *data, struct ext_workspace_handle_v1 *handle, struct wl_array *coordinates) {
    struct workspace *workspace = data;
    workspace->number = 0;
    if (coordinates->size == sizeof(uint32_t)) {
        uint32_t number;
        memcpy(&number, coordinates->data, sizeof(number));
        if (number >= 1 && number <= MAX_WORKSPACES) workspace->number = number;
    }
}

static void workspace_removed(void *data, struct ext_workspace_handle_v1 *handle) {
    ((struct workspace *)data)->number = 0;
}

static void new_workspace(void *data, struct ext_workspace_manager_v1 *manager,
                          struct ext_workspace_handle_v1 *handle) {
    static const struct ext_workspace_handle_v1_listener listener = {
        .id = ignore_string, .name = ignore_string, .coordinates = workspace_coordinates,
        .state = ignore_uint, .capabilities = ignore_uint, .removed = workspace_removed,
    };
    struct workspace **list = data;
    struct workspace *workspace = g_new0(struct workspace, 1);
    workspace->handle = handle;
    workspace->next = *list;
    *list = workspace;
    ext_workspace_handle_v1_add_listener(handle, &listener, workspace);
}

static const struct ext_workspace_manager_v1_listener workspace_listener = {
    .workspace_group = ignore_group, .workspace = new_workspace,
    .done = ignore_manager_event, .finished = ignore_manager_event,
};

static void registry_global(void *data, struct wl_registry *registry, uint32_t name,
                            const char *interface, uint32_t version) {
    struct connection *connection = data;
    if (!strcmp(interface, wl_shm_interface.name))
        connection->shm = wl_registry_bind(registry, name, &wl_shm_interface, 1);
    else if (!strcmp(interface, ext_workspace_manager_v1_interface.name))
        connection->workspaces = wl_registry_bind(registry, name, &ext_workspace_manager_v1_interface, 1);
    else if (!strcmp(interface, hyprland_workspace_image_capture_source_manager_v1_interface.name))
        connection->sources = wl_registry_bind(registry, name, &hyprland_workspace_image_capture_source_manager_v1_interface, 1);
    else if (!strcmp(interface, ext_image_copy_capture_manager_v1_interface.name))
        connection->copies = wl_registry_bind(registry, name, &ext_image_copy_capture_manager_v1_interface, 1);
}

static void registry_removed(void *data, struct wl_registry *registry, uint32_t name) {}

static void frame_transform(void *data, struct ext_image_copy_capture_frame_v1 *frame, uint32_t transform) {
    ((struct capture *)data)->transform = transform;
}

static void frame_damage(void *data, struct ext_image_copy_capture_frame_v1 *frame,
                         int32_t x, int32_t y, int32_t width, int32_t height) {}
static void frame_time(void *data, struct ext_image_copy_capture_frame_v1 *frame,
                       uint32_t seconds_hi, uint32_t seconds_lo, uint32_t ns) {}

static void frame_ready(void *data, struct ext_image_copy_capture_frame_v1 *frame) {
    struct capture *capture = data;
    capture->done = true;
    capture->ready = true;
}

static void frame_failed(void *data, struct ext_image_copy_capture_frame_v1 *frame, uint32_t reason) {
    ((struct capture *)data)->done = true;
}

static const struct ext_image_copy_capture_frame_v1_listener frame_listener = {
    .transform = frame_transform, .damage = frame_damage, .presentation_time = frame_time,
    .ready = frame_ready, .failed = frame_failed,
};

static void session_size(void *data, struct ext_image_copy_capture_session_v1 *session,
                         uint32_t width, uint32_t height) {
    struct capture *capture = data;
    if (!capture->frame) {
        capture->width = width;
        capture->height = height;
    }
}

static void session_shm_format(void *data, struct ext_image_copy_capture_session_v1 *session, uint32_t format) {
    struct capture *capture = data;
    if (capture->frame || (format != WL_SHM_FORMAT_XRGB8888 && format != WL_SHM_FORMAT_ARGB8888 &&
                           format != WL_SHM_FORMAT_XBGR8888 && format != WL_SHM_FORMAT_ABGR8888))
        return;
    capture->format = format;
    capture->has_format = true;
}

static void session_device(void *data, struct ext_image_copy_capture_session_v1 *session,
                           struct wl_array *device) {}
static void session_dma_format(void *data, struct ext_image_copy_capture_session_v1 *session,
                               uint32_t format, struct wl_array *modifiers) {}

static void session_constraints(void *data, struct ext_image_copy_capture_session_v1 *session) {
    struct capture *capture = data;
    if (capture->frame || capture->done) return;
    if (!capture->has_format || !capture->width || !capture->height ||
        capture->width > 16384 || capture->height > 16384) {
        capture->done = true;
        return;
    }

    capture->size = (size_t)capture->width * capture->height * 4;
    int fd = memfd_create("vesper-workspace", MFD_CLOEXEC);
    if (fd >= 0 && ftruncate(fd, capture->size) == 0)
        capture->data = mmap(NULL, capture->size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (!capture->data || capture->data == MAP_FAILED) {
        if (fd >= 0) close(fd);
        capture->data = NULL;
        capture->done = true;
        return;
    }

    struct wl_shm_pool *pool = wl_shm_create_pool(capture->connection->shm, fd, capture->size);
    capture->buffer = wl_shm_pool_create_buffer(pool, 0, capture->width, capture->height,
                                               capture->width * 4, capture->format);
    wl_shm_pool_destroy(pool);
    close(fd);
    capture->frame = ext_image_copy_capture_session_v1_create_frame(session);
    ext_image_copy_capture_frame_v1_add_listener(capture->frame, &frame_listener, capture);
    ext_image_copy_capture_frame_v1_attach_buffer(capture->frame, capture->buffer);
    ext_image_copy_capture_frame_v1_damage_buffer(capture->frame, 0, 0, capture->width, capture->height);
    ext_image_copy_capture_frame_v1_capture(capture->frame);
}

static void session_stopped(void *data, struct ext_image_copy_capture_session_v1 *session) {
    ((struct capture *)data)->done = true;
}

static const struct ext_image_copy_capture_session_v1_listener session_listener = {
    .buffer_size = session_size, .shm_format = session_shm_format,
    .dmabuf_device = session_device, .dmabuf_format = session_dma_format,
    .done = session_constraints, .stopped = session_stopped,
};

static uint32_t sample_pixel(const struct capture *capture, uint32_t x, uint32_t y) {
    uint32_t orig_x = x, orig_y = y;
    switch (capture->transform % 4) {
        case 1: orig_x = capture->width - 1 - y; orig_y = x; break;
        case 2: orig_x = capture->width - 1 - x; orig_y = capture->height - 1 - y; break;
        case 3: orig_x = y; orig_y = capture->height - 1 - x; break;
    }
    if (capture->transform >= WL_OUTPUT_TRANSFORM_FLIPPED) orig_x = capture->width - 1 - orig_x;
    uint32_t pixel;
    memcpy(&pixel, capture->data + ((size_t)orig_y * capture->width + orig_x) * 4, sizeof(pixel));
    return pixel;
}

static void emit_preview(int number, const struct capture *capture) {
    uint32_t width = capture->width, height = capture->height;
    if (capture->transform % 2) {
        width = capture->height;
        height = capture->width;
    }
    const double scale = MIN(1.0, MIN((double)PREVIEW_WIDTH / width, (double)PREVIEW_HEIGHT / height));
    png_image image = {
        .version = PNG_IMAGE_VERSION, .width = MAX(1, (uint32_t)(width * scale)),
        .height = MAX(1, (uint32_t)(height * scale)), .format = PNG_FORMAT_RGB,
    };
    uint8_t *rgb = g_malloc(PNG_IMAGE_SIZE(image));
    bool blue_first = capture->format == WL_SHM_FORMAT_XBGR8888 || capture->format == WL_SHM_FORMAT_ABGR8888;
    for (uint32_t y = 0; y < image.height; ++y) {
        for (uint32_t x = 0; x < image.width; ++x) {
            uint32_t pixel = sample_pixel(capture, (x * width + width / 2) / image.width,
                                         (y * height + height / 2) / image.height);
            size_t offset = ((size_t)y * image.width + x) * 3;
            rgb[offset] = pixel >> (blue_first ? 0 : 16);
            rgb[offset + 1] = pixel >> 8;
            rgb[offset + 2] = pixel >> (blue_first ? 16 : 0);
        }
    }

    png_alloc_size_t length = 0;
    if (png_image_write_to_memory(&image, NULL, &length, 0, rgb, 0, NULL)) {
        uint8_t *png = g_malloc(length);
        if (png_image_write_to_memory(&image, png, &length, 0, rgb, 0, NULL)) {
            char *encoded = g_base64_encode(png, length);
            printf("%d %s\n", number, encoded);
            g_free(encoded);
        }
        g_free(png);
    }
    g_free(rgb);
}

int main(void) {
    struct wl_display *display = wl_display_connect(NULL);
    if (!display) return 1;
    struct connection connection = {0};
    static const struct wl_registry_listener registry_listener = {
        .global = registry_global, .global_remove = registry_removed,
    };
    struct wl_registry *registry = wl_display_get_registry(display);
    wl_registry_add_listener(registry, &registry_listener, &connection);
    if (wl_display_roundtrip(display) < 0 || !connection.shm || !connection.workspaces ||
        !connection.sources || !connection.copies) {
        fprintf(stderr, "Hyprland workspace capture is unavailable.\n");
        wl_display_disconnect(display);
        return 1;
    }

    struct workspace *workspaces = NULL;
    ext_workspace_manager_v1_add_listener(connection.workspaces, &workspace_listener, &workspaces);
    if (wl_display_roundtrip(display) < 0) {
        wl_display_disconnect(display);
        return 1;
    }

    struct capture captures[MAX_WORKSPACES] = {0};
    for (struct workspace *workspace = workspaces; workspace; workspace = workspace->next) {
        if (!workspace->number) continue;
        struct capture *capture = &captures[workspace->number - 1];
        if (capture->session) continue;
        struct ext_image_capture_source_v1 *source = hyprland_workspace_image_capture_source_manager_v1_create_source(
            connection.sources, workspace->handle,
            HYPRLAND_WORKSPACE_IMAGE_CAPTURE_SOURCE_MANAGER_V1_CAPTURE_MODE_EVERYTHING);
        capture->connection = &connection;
        capture->session = ext_image_copy_capture_manager_v1_create_session(connection.copies, source, 0);
        ext_image_copy_capture_session_v1_add_listener(capture->session, &session_listener, capture);
        ext_image_capture_source_v1_destroy(source);
    }

    for (;;) {
        bool pending = false;
        for (int i = 0; i < MAX_WORKSPACES; ++i)
            pending |= captures[i].session && !captures[i].done;
        if (!pending || wl_display_dispatch(display) < 0) break;
    }

    for (int i = 0; i < MAX_WORKSPACES; ++i) {
        struct capture *capture = &captures[i];
        if (capture->ready) emit_preview(i + 1, capture);
        if (capture->data) munmap(capture->data, capture->size);
    }
    wl_display_disconnect(display);
    while (workspaces) {
        struct workspace *next = workspaces->next;
        g_free(workspaces);
        workspaces = next;
    }
    return 0;
}
