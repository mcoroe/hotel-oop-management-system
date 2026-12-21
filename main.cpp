#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QDir>
#include <QFileInfo>
#include <QUrl>
#include <QObject>
#include <QDebug>
#include <QSettings>
#include <QVariantMap>

#include "src/hotelbridge.h"

/* ============================================================
 * Small helper for persisting camera settings (QSettings).
 * Exposed to QML as "cameraStore".
 * ============================================================ */
class CameraStore : public QObject
{
    Q_OBJECT
public:
    explicit CameraStore(QObject* parent = nullptr) : QObject(parent), m_settings(QStringLiteral("HotelOOP"), QStringLiteral("co_hotel")) {}

    Q_INVOKABLE QVariantMap load() const
    {
        QVariantMap m;
        m.insert(QStringLiteral("hasSavedCamera"), m_settings.value(QStringLiteral("camera/hasSavedCamera"), false).toBool());
        m.insert(QStringLiteral("camX"), m_settings.value(QStringLiteral("camera/camX"), 0.0).toDouble());
        m.insert(QStringLiteral("camY"), m_settings.value(QStringLiteral("camera/camY"), 180.0).toDouble());
        m.insert(QStringLiteral("camZ"), m_settings.value(QStringLiteral("camera/camZ"), 650.0).toDouble());
        m.insert(QStringLiteral("camRotX"), m_settings.value(QStringLiteral("camera/camRotX"), -8.0).toDouble());
        m.insert(QStringLiteral("camRotY"), m_settings.value(QStringLiteral("camera/camRotY"), 0.0).toDouble());
        m.insert(QStringLiteral("camFov"), m_settings.value(QStringLiteral("camera/camFov"), 60.0).toDouble());
        m.insert(QStringLiteral("camLocked"), m_settings.value(QStringLiteral("camera/camLocked"), false).toBool());
        return m;
    }

    Q_INVOKABLE void save(double camX, double camY, double camZ, double camRotX, double camRotY, double camFov, bool camLocked)
    {
        m_settings.setValue(QStringLiteral("camera/hasSavedCamera"), true);
        m_settings.setValue(QStringLiteral("camera/camX"), camX);
        m_settings.setValue(QStringLiteral("camera/camY"), camY);
        m_settings.setValue(QStringLiteral("camera/camZ"), camZ);
        m_settings.setValue(QStringLiteral("camera/camRotX"), camRotX);
        m_settings.setValue(QStringLiteral("camera/camRotY"), camRotY);
        m_settings.setValue(QStringLiteral("camera/camFov"), camFov);
        m_settings.setValue(QStringLiteral("camera/camLocked"), camLocked);
        m_settings.sync();
    }

    Q_INVOKABLE void clear()
    {
        m_settings.remove(QStringLiteral("camera"));
        m_settings.sync();
    }

private:
    QSettings m_settings;
};

#include "main.moc"

/* ============================================================
 * Application entry point
 * - Qt 6 Quick/Quick3D application
 * - Exposes HotelBridge and verified model URLs to QML
 * - Logs exact file existence/path diagnostics for 3D assets
 * ============================================================ */
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("HotelOOP"));
    app.setApplicationName(QStringLiteral("co_hotel"));

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    HotelBridge bridge;
    CameraStore cameraStore;
    QQmlApplicationEngine engine;

    const QString appDirPath = QCoreApplication::applicationDirPath();
    const QString sourceDirPath = QStringLiteral(CO_HOTEL_SOURCE_DIR);

    const QString lobbyAppPath = QDir(appDirPath).filePath(QStringLiteral("3d_modula/restaurant_in_the_evening.glb"));
    const QString managerAppPath = QDir(appDirPath).filePath(QStringLiteral("3d_modula/man.glb"));
    const QString lobbySourcePath = QDir(sourceDirPath).filePath(QStringLiteral("3d_modula/restaurant_in_the_evening.glb"));
    const QString managerSourcePath = QDir(sourceDirPath).filePath(QStringLiteral("3d_modula/man.glb"));

    const QString previewAppPath = QDir(appDirPath).filePath(QStringLiteral("3d_modula/hotel-lobby.webp"));
    const QString previewSourcePath = QDir(sourceDirPath).filePath(QStringLiteral("3d_modula/hotel-lobby.webp"));
    const QString audioAppPath = QDir(appDirPath).filePath(QStringLiteral("3d_modula/_i wish i could stay_ - adolescent dreams(MP3_160K).wav"));
    const QString audioSourcePath = QDir(sourceDirPath).filePath(QStringLiteral("3d_modula/_i wish i could stay_ - adolescent dreams(MP3_160K).wav"));

    const QFileInfo lobbyAppInfo(lobbyAppPath);
    const QFileInfo managerAppInfo(managerAppPath);
    const QFileInfo lobbySourceInfo(lobbySourcePath);
    const QFileInfo managerSourceInfo(managerSourcePath);
    const QFileInfo previewAppInfo(previewAppPath);
    const QFileInfo previewSourceInfo(previewSourcePath);
    const QFileInfo audioAppInfo(audioAppPath);
    const QFileInfo audioSourceInfo(audioSourcePath);

    const QUrl lobbyAppUrl = QUrl::fromLocalFile(lobbyAppInfo.absoluteFilePath());
    const QUrl managerAppUrl = QUrl::fromLocalFile(managerAppInfo.absoluteFilePath());
    const QUrl lobbySourceUrl = QUrl::fromLocalFile(lobbySourceInfo.absoluteFilePath());
    const QUrl managerSourceUrl = QUrl::fromLocalFile(managerSourceInfo.absoluteFilePath());
    const QUrl previewAppUrl = QUrl::fromLocalFile(previewAppInfo.absoluteFilePath());
    const QUrl previewSourceUrl = QUrl::fromLocalFile(previewSourceInfo.absoluteFilePath());
    const QUrl audioAppUrl = QUrl::fromLocalFile(audioAppInfo.absoluteFilePath());
    const QUrl audioSourceUrl = QUrl::fromLocalFile(audioSourceInfo.absoluteFilePath());

    qInfo() << "[Assets] appDirPath=" << QDir::toNativeSeparators(appDirPath);
    qInfo() << "[Assets] sourceDirPath=" << QDir::toNativeSeparators(sourceDirPath);
    qInfo() << "[Assets] lobby app path=" << QDir::toNativeSeparators(lobbyAppInfo.absoluteFilePath()) << "exists=" << lobbyAppInfo.exists() << "size=" << lobbyAppInfo.size();
    qInfo() << "[Assets] manager app path=" << QDir::toNativeSeparators(managerAppInfo.absoluteFilePath()) << "exists=" << managerAppInfo.exists() << "size=" << managerAppInfo.size();
    qInfo() << "[Assets] lobby source path=" << QDir::toNativeSeparators(lobbySourceInfo.absoluteFilePath()) << "exists=" << lobbySourceInfo.exists() << "size=" << lobbySourceInfo.size();
    qInfo() << "[Assets] manager source path=" << QDir::toNativeSeparators(managerSourceInfo.absoluteFilePath()) << "exists=" << managerSourceInfo.exists() << "size=" << managerSourceInfo.size();
    qInfo() << "[Assets] lobby app URL=" << lobbyAppUrl.toString();
    qInfo() << "[Assets] manager app URL=" << managerAppUrl.toString();
    qInfo() << "[Assets] lobby source URL=" << lobbySourceUrl.toString();
    qInfo() << "[Assets] manager source URL=" << managerSourceUrl.toString();
    qInfo() << "[Assets] preview app path=" << QDir::toNativeSeparators(previewAppInfo.absoluteFilePath()) << "exists=" << previewAppInfo.exists();
    qInfo() << "[Assets] audio app path=" << QDir::toNativeSeparators(audioAppInfo.absoluteFilePath()) << "exists=" << audioAppInfo.exists();
    qInfo() << "[Assets] preview source path=" << QDir::toNativeSeparators(previewSourceInfo.absoluteFilePath()) << "exists=" << previewSourceInfo.exists();
    qInfo() << "[Assets] audio source path=" << QDir::toNativeSeparators(audioSourceInfo.absoluteFilePath()) << "exists=" << audioSourceInfo.exists();

    engine.rootContext()->setContextProperty(QStringLiteral("hotelBridge"), &bridge);
    engine.rootContext()->setContextProperty(QStringLiteral("cameraStore"), &cameraStore);
    engine.rootContext()->setContextProperty(QStringLiteral("appDir"), QUrl::fromLocalFile(appDirPath).toString());
    engine.rootContext()->setContextProperty(QStringLiteral("sourceDir"), QUrl::fromLocalFile(sourceDirPath).toString());

    engine.rootContext()->setContextProperty(QStringLiteral("lobbyAppUrl"), lobbyAppUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("managerAppUrl"), managerAppUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("lobbySourceUrl"), lobbySourceUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("managerSourceUrl"), managerSourceUrl.toString());

    engine.rootContext()->setContextProperty(QStringLiteral("lobbyAppExists"), lobbyAppInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("managerAppExists"), managerAppInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("lobbySourceExists"), lobbySourceInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("managerSourceExists"), managerSourceInfo.exists());

    engine.rootContext()->setContextProperty(QStringLiteral("previewAppUrl"), previewAppUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("previewSourceUrl"), previewSourceUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("audioAppUrl"), audioAppUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("audioSourceUrl"), audioSourceUrl.toString());
    engine.rootContext()->setContextProperty(QStringLiteral("previewAppExists"), previewAppInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("previewSourceExists"), previewSourceInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("audioAppExists"), audioAppInfo.exists());
    engine.rootContext()->setContextProperty(QStringLiteral("audioSourceExists"), audioSourceInfo.exists());

    engine.addImportPath(QStringLiteral("qrc:/"));
    engine.addImportPath(appDirPath);
    engine.addImportPath(sourceDirPath);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::warnings,
        &app,
        [](const QList<QQmlError>& warnings) {
            for (const QQmlError& warning : warnings) {
                qWarning().noquote() << warning.toString();
            }
        });

    engine.loadFromModule(QStringLiteral("co_hotel"), QStringLiteral("Main"));

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "loadFromModule(co_hotel, Main) failed. Trying direct QRC URL...";
        engine.load(QUrl(QStringLiteral("qrc:/co_hotel/qml/Main.qml")));
    }

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "Direct QRC load failed. Trying source directory fallback...";
        engine.load(QUrl::fromLocalFile(QDir(sourceDirPath).filePath(QStringLiteral("qml/Main.qml"))));
    }

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "All QML load attempts failed. No UI can be shown.";
        return -1;
    }

    qInfo() << "Application started. 3D model diagnostics are active.";
    return app.exec();
}
