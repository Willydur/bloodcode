// Pictures of files that are not text, drawn by the system. Every function can run on any thread.
#pragma once
#include <stddef.h>
#include <stdint.h>

enum { PREVIEW_NONE = 0, PREVIEW_IMAGE = 1, PREVIEW_PDF = 2, PREVIEW_VECTOR = 3, PREVIEW_THUMBNAIL = 4 };

// Says how `path` can be shown, and writes each page's width and height in points to `sizes`.
// `count` gets the number of pages, which can be more than `sizes` holds.
int32_t bloodcode_preview_inspect(const uint8_t *path, size_t path_len, float *sizes, size_t sizes_len, uint32_t *count);

// Draws one page into `rgba`, exactly w * h * 4 bytes, straight alpha removed. Returns 1 when drawn.
int32_t bloodcode_preview_render(const uint8_t *path, size_t path_len, int32_t kind, uint32_t page,
                                 uint32_t w, uint32_t h, uint8_t *rgba, size_t rgba_len);
