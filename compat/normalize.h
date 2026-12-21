// Normalize software outputs before PipeWire consumers see the pixels.
// A monitor can advertise a vertical transform even when Y_INVERT is unset.
static bool drift_normalize(struct xdpw_screencast_instance *cast) {
    struct xdpw_buffer *buf = cast->current_frame.xdpw_buffer;
    if (!buf || buf->buffer_type != WL_SHM ||
        cast->current_frame.transformation != WL_OUTPUT_TRANSFORM_FLIPPED_180) {
        return true;
    }
    const size_t stride = buf->stride[0], rows = buf->height, length = buf->size[0];
    struct stat st;
    if (!rows || !stride || buf->offset[0] != 0 || buf->plane_count != 1 ||
        rows > length / stride || fstat(buf->fd[0], &st) != 0 ||
        st.st_size < (off_t)length) {
        return false;
    }
    if (!cast->current_frame.y_invert) {
        unsigned char *line = malloc(stride);
        if (!line) return false;
        unsigned char *pixels = mmap(NULL, length, PROT_READ | PROT_WRITE, MAP_SHARED, buf->fd[0], 0);
        if (pixels == MAP_FAILED) {
            free(line);
            return false;
        }
        for (size_t y = 0; y < rows / 2; ++y) {
            unsigned char *top = pixels + y * stride;
            unsigned char *bottom = pixels + (rows - 1 - y) * stride;
            memcpy(line, top, stride);
            memcpy(top, bottom, stride);
            memcpy(bottom, line, stride);
        }
        munmap(pixels, length);
        free(line);
    }
    cast->current_frame.y_invert = false;
    cast->current_frame.transformation = WL_OUTPUT_TRANSFORM_NORMAL;
    cast->current_frame.damage.size = 0;
    struct xdpw_frame_damage *area = wl_array_add(&cast->current_frame.damage, sizeof(*area));
    if (!area) return false;
    *area = (struct xdpw_frame_damage){0, 0, buf->width, buf->height};
    return true;
}
