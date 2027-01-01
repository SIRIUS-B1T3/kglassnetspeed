#include "kglassblurhelper.h"

#include <KWindowEffects>
#include <QtGlobal>

#include <algorithm>
#include <cmath>

KGlassBlurHelper::KGlassBlurHelper(QObject *parent)
    : QObject(parent)
{
}

bool KGlassBlurHelper::blurAvailable() const
{
    return KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind);
}

bool KGlassBlurHelper::contrastAvailable() const
{
    return KWindowEffects::isEffectAvailable(KWindowEffects::BackgroundContrast);
}

QRegion KGlassBlurHelper::roundedRectRegion(int x, int y, int width, int height, int radius, int shadowPad)
{
    const int pad = std::max(0, shadowPad);
    const int rx = x + pad;
    const int ry = y + pad;
    const int rw = width - (2 * pad);
    const int rh = height - (2 * pad);

    if (rw <= 0 || rh <= 0) {
        return QRegion();
    }

    const int r = std::clamp(radius, 0, std::min(rw, rh) / 2);
    if (r <= 0) {
        return QRegion(rx, ry, rw, rh);
    }

    QRegion region;

    // Orta tam genişlikli dikdörtgen
    const int midH = rh - (2 * r);
    if (midH > 0) {
        region += QRect(rx, ry + r, rw, midH);
    }

    // Piksel satırı bazlı kesin çember taraması (scanline rounded corners)
    const double rf = static_cast<double>(r);
    const double r2 = rf * rf;

    for (int i = 0; i < r; ++i) {
        const double dy = rf - (static_cast<double>(i) + 0.5);
        const double dx = rf - std::sqrt(std::max(0.0, r2 - (dy * dy)));
        const int inset = static_cast<int>(std::ceil(dx));
        const int spanW = rw - (2 * inset);

        if (spanW > 0) {
            region += QRect(rx + inset, ry + i, spanW, 1);
            region += QRect(rx + inset, ry + rh - 1 - i, spanW, 1);
        }
    }

    return region;
}

bool KGlassBlurHelper::applyBlur(QWindow *window,
                                 int x,
                                 int y,
                                 int width,
                                 int height,
                                 int radius,
                                 int shadowPad,
                                 bool enableContrast,
                                 qreal contrast,
                                 qreal intensity,
                                 qreal saturation) const
{
    if (!window) {
        return false;
    }

    if (!KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind)) {
        return false;
    }

    const QRegion region = roundedRectRegion(x, y, width, height, radius, shadowPad);
    if (region.isEmpty()) {
        clearBlur(window);
        return false;
    }

    KWindowEffects::enableBlurBehind(window, true, region);

    if (enableContrast && KWindowEffects::isEffectAvailable(KWindowEffects::BackgroundContrast)) {
        KWindowEffects::enableBackgroundContrast(
            window,
            true,
            qBound(0.2, contrast, 3.0),
            qBound(0.2, intensity, 2.5),
            qBound(0.0, saturation, 3.0),
            region
        );
    } else if (KWindowEffects::isEffectAvailable(KWindowEffects::BackgroundContrast)) {
        KWindowEffects::enableBackgroundContrast(window, false);
    }

    return true;
}

void KGlassBlurHelper::clearBlur(QWindow *window) const
{
    if (!window) {
        return;
    }

    KWindowEffects::enableBlurBehind(window, false);
    if (KWindowEffects::isEffectAvailable(KWindowEffects::BackgroundContrast)) {
        KWindowEffects::enableBackgroundContrast(window, false);
    }
}
