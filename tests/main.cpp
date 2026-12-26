#include <QDir>
#include <QQmlContext>
#include <QQmlEngine>
#include <QtQml/qqmlextensionplugin.h>
#include <QtQuickTest>

Q_IMPORT_QML_PLUGIN(QmlDesignSystemPlugin)

class Setup : public QObject
{
    Q_OBJECT

public slots:
    void qmlEngineAvailable(QQmlEngine *engine)
    {
        QStringList files;
        for (const QFileInfo &file : QDir(EXAMPLES_DIR).entryInfoList({"*.qml"}, QDir::Files, QDir::Name))
            files << file.absoluteFilePath();
        engine->rootContext()->setContextProperty("exampleFiles", files);
    }
};

QUICK_TEST_MAIN_WITH_SETUP(components, Setup)

#include "main.moc"
