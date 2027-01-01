#pragma once

#include "core/appsettings.h"

#include <QJsonObject>
#include <QJsonValue>

// Decendant's own settings (the "lab" group LabPrefs.qml writes: reference shots, NEXT GRIND
// choices, home screen choices) in a backup and in the Wi-Fi transfer. Reference shots name
// shots by id, which a restore keeps (importDatabaseStatic renumbers only a taken id).
namespace LabSettingsBackup {

inline constexpr char kGroup[] = "lab";
// A once-only repair of this device's own database; the restored one may still need it.
inline constexpr char kRecheckKey[] = "grindBadgeRecheck";

inline QJsonObject toJson()
{
    AppSettings settings;
    settings.beginGroup(QString::fromLatin1(kGroup));
    QJsonObject out;
    const QStringList keys = settings.childKeys();
    for (const QString& key : keys)
        if (key != QLatin1String(kRecheckKey))
            out.insert(key, QJsonValue::fromVariant(settings.value(key)));
    return out;
}

// `keepExisting` (a merge): a choice already made on this device stays.
inline void apply(const QJsonObject& lab, bool keepExisting)
{
    AppSettings settings;
    settings.beginGroup(QString::fromLatin1(kGroup));
    for (auto it = lab.begin(); it != lab.end(); ++it) {
        if (it.key() == QLatin1String(kRecheckKey) || it.key().contains(QLatin1Char('/'))
            || (keepExisting && settings.contains(it.key())))
            continue;
        settings.setValue(it.key(), it.value().toVariant());
    }
    settings.sync();
}

} // namespace LabSettingsBackup
