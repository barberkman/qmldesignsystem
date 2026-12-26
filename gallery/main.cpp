#include <QCommandLineParser>
#include <QDir>
#include <QGuiApplication>
#include <QImage>
#include <QQmlApplicationEngine>
#include <QQmlComponent>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTest>
#include <QtQml/qqmlextensionplugin.h>

Q_IMPORT_QML_PLUGIN(ExamplesPlugin)
Q_IMPORT_QML_PLUGIN(QmlDesignSystemPlugin)

static const QString kExamplesDir = ":/qt/qml/Examples";

// "Button" for ButtonExample.qml, and so on.
static QStringList exampleNames()
{
    QStringList names = QDir(kExamplesDir).entryList({"*Example.qml"}, QDir::Files, QDir::Name);
    for (QString &name : names)
        name.chop(qstrlen("Example.qml"));
    return names;
}

// Opens the popup an example is about, which otherwise takes a click.
static void openPopup(QObject *example)
{
    for (QObject *object : example->findChildren<QObject *>()) {
        if (object->inherits("QQuickPopup")) {
            object->setProperty("visible", true);
            return;
        }
    }
}

static bool renderExample(QQmlEngine &engine, const QString &name, const QString &mode, const QString &file)
{
    QObject *theme = engine.singletonInstance<QObject *>("QmlDesignSystem", "Theme");
    theme->setProperty("mode", mode);

    QQmlComponent component(&engine, QUrl("qrc" + kExamplesDir + "/" + name + "Example.qml"));
    std::unique_ptr<QObject> object(component.create());
    auto *item = qobject_cast<QQuickItem *>(object.get());
    if (!item) {
        qWarning().noquote() << component.errorString();
        return false;
    }

    // Room for what opens beside the example.
    static const QHash<QString, QSize> kPopupSizes = {
        {"Dialog", {520, 320}}, {"Menu", {280, 240}}, {"ToolTip", {200, 110}}};
    const bool hasPopup = kPopupSizes.contains(name);

    QQuickWindow window;
    const int margin = 24;
    item->setParentItem(window.contentItem());
    item->setPosition(name == "ToolTip" ? QPointF(82, 50) : QPointF(margin, margin));
    const auto *colors = theme->property("color").value<QObject *>();
    window.setColor(colors->property("canvas").value<QColor>());
    window.show();
    QTest::qWait(50); // layouts settle
    window.resize(hasPopup ? kPopupSizes[name]
                           : QSize(qCeil(item->width()) + 2 * margin, qCeil(item->height()) + 2 * margin));
    if (hasPopup)
        openPopup(item);
    QTest::qWait(hasPopup ? 900 : 300); // animations end, tooltips appear
    return window.grabWindow().save(file);
}

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QCommandLineParser parser;
    const QCommandLineOption renderOption("render", "Write a picture of each example into this folder.", "folder");
    parser.addOption(renderOption);
    parser.addHelpOption();
    parser.process(app);

    QQmlApplicationEngine engine;
    if (parser.isSet(renderOption)) {
        const QDir dir(parser.value(renderOption));
        dir.mkpath(".");
        bool ok = true;
        for (const QString &name : exampleNames()) {
            for (const QString mode : {"light", "dark"})
                ok &= renderExample(engine, name, mode, dir.filePath("Ds" + name + "-" + mode + ".png"));
        }
        return ok ? 0 : 1;
    }

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.setInitialProperties({{"examples", exampleNames()}});
    engine.loadFromModule("Gallery", "Main");
    return app.exec();
}
