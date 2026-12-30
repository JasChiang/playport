// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <math.h>
#include <stdbool.h>

typedef struct { double x, y, width, height; } DuoBox;
typedef struct { DuoBox picture, controls; } DuoLayout;

// UIKit reports an angle in radians. Keep the last posture while crossing the dead band.
static inline bool duo_fold_state(bool prior, bool partial, double degrees) {
    if (!partial) return false;
    if (degrees > 0 && degrees <= 145) return true;
    if (degrees >= 160) return false;
    return prior;
}

static inline DuoLayout duo_layout(double w, double h, double aspect, bool inner,
                                   bool folded, double top, double side, double bottom) {
    DuoLayout out = {{0,0,w,h}, {0,0,w,h}};
    if (w < 1 || h < 1) return out;
    if (!isfinite(aspect) || aspect <= 0) aspect = 16.0 / 9;
    bool upright = h > w;
    double gap = inner && folded ? 12 : 0;
    // Ignore stale landscape insets on rotation. Reserve the camera on the cover.
    double left = !inner && !upright ? fmin(w / 4, fmax(0, side)) : 0;
    double y = upright ? fmin(h / 4, fmax(0, top)) : 0;
    double limit = upright ? floor(h / 2) - gap : h - fmin(h / 4, fmax(0, bottom));
    double width = fmin(w - 2 * left, fmax(1, limit - y) * aspect);
    double height = width / aspect;
    if (upright && inner) y += fmax(0, (limit - y - height) / 2);
    out.picture = (DuoBox){(w - width) / 2, y, width, height};
    if (upright) {
        double start = inner ? floor(h / 2) + gap : ceil(y + height);
        out.controls = (DuoBox){0, start, w, h - start};
    }
    return out;
}
