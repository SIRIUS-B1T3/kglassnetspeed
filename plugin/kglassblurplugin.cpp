#include "kglassblurplugin.h"
#include "kglassblurhelper.h"

#include <QQmlEngine>

void KGlassBlurPlugin::registerTypes(const char *uri)
{
    qmlRegisterType<KGlassBlurHelper>(uri, 1, 0, "KGlassBlurHelper");
}
