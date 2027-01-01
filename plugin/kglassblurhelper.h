#pragma once

#include <QObject>
#include <QRegion>
#include <QWindow>

class KGlassBlurHelper : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool blurAvailable READ blurAvailable CONSTANT)
    Q_PROPERTY(bool contrastAvailable READ contrastAvailable CONSTANT)

public:
    explicit KGlassBlurHelper(QObject *parent = nullptr);

    bool blurAvailable() const;
    bool contrastAvailable() const;

    Q_INVOKABLE bool applyBlur(QWindow *window,
                               int x,
                               int y,
                               int width,
                               int height,
                               int radius,
                               int shadowPad = 0,
                               bool enableContrast = true,
                               qreal contrast = 1.08,
                               qreal intensity = 1.05,
                               qreal saturation = 1.15) const;

    Q_INVOKABLE void clearBlur(QWindow *window) const;

    static QRegion roundedRectRegion(int x, int y, int width, int height, int radius, int shadowPad = 0);
};
