#include "hotelbridge.h"

/* ============================================================
 * HotelBridge implementation
 * Delegates business rules to HotelSystem; converts results for QML.
 * ============================================================ */

HotelBridge::HotelBridge(QObject* parent)
    : QObject(parent),
      m_system(),
      m_vipActive(false),
      m_lastMessage(QStringLiteral("Welcome to the Hotel Management System.")) {
}

/* ---------- Property getters ---------- */

int HotelBridge::reservationCount() const {
    return static_cast<int>(m_system.getReservations().size());
}

int HotelBridge::occupiedRooms() const {
    return m_system.occupiedCount();
}

int HotelBridge::availableRooms() const {
    return m_system.availableCount();
}

double HotelBridge::occupancyRate() const {
    return m_system.occupancyRate();
}

double HotelBridge::totalRevenue() const {
    return m_system.totalRevenue();
}

bool HotelBridge::vipActive() const {
    return m_vipActive;
}

QString HotelBridge::lastMessage() const {
    return m_lastMessage;
}

/* ---------- Internal helpers ---------- */

QVariantMap HotelBridge::roomToMap(const Room& room) const {
    QVariantMap map;
    map["roomNumber"] = room.getRoomNumber();
    map["floor"] = room.getFloor();
    map["capacity"] = room.capacity();
    map["rate"] = room.getBaseRatePerNight();
    map["occupied"] = room.isOccupied();
    map["type"] = QString::fromStdString(room.typeName());
    return map;
}

QVariantMap HotelBridge::reservationToMap(const Reservation& res) const {
    QVariantMap map;
    map["id"] = res.getId();
    map["guestName"] = QString::fromStdString(res.getGuest().fullName());
    map["firstName"] = QString::fromStdString(res.getGuest().getFirstName());
    map["lastName"] = QString::fromStdString(res.getGuest().getLastName());
    map["phone"] = QString::fromStdString(res.getGuest().getPhone());
    map["nights"] = res.getNights();
    map["tier"] = QString::fromStdString(res.getCard().getTierName());
    map["discountPercent"] = static_cast<int>(res.getCard().getDiscountRate() * 100.0);
    map["perks"] = QString::fromStdString(res.getCard().getPerks());
    map["total"] = res.calculateTotal();

    if (res.getRoom() != nullptr) {
        map["roomNumber"] = res.getRoom()->getRoomNumber();
        map["floor"] = res.getRoom()->getFloor();
        map["capacity"] = res.getRoom()->capacity();
        map["roomType"] = QString::fromStdString(res.getRoom()->typeName());
        map["rate"] = res.getRoom()->getBaseRatePerNight();
    } else {
        map["roomNumber"] = 0;
        map["floor"] = 0;
        map["capacity"] = 0;
        map["roomType"] = QStringLiteral("None");
        map["rate"] = 0.0;
    }

    return map;
}

void HotelBridge::setMessage(const QString& msg, bool isError) {
    m_lastMessage = msg;
    emit messageChanged();

    if (isError) {
        emit errorOccurred(msg);
    } else {
        emit infoOccurred(msg);
    }
}

void HotelBridge::updateVipState(bool active, bool emitCelebration) {
    if (m_vipActive != active) {
        m_vipActive = active;
        emit vipActiveChanged();
        emit vipTierSelected(m_vipActive);
    }

    if (emitCelebration && active) {
        emit managerAnimationTriggered(QStringLiteral("vip"));
    }
}

/* ---------- Menu 2: list/model ---------- */

QVariantList HotelBridge::reservations() const {
    QVariantList list;
    const auto& items = m_system.getReservations();
    list.reserve(static_cast<int>(items.size()));

    for (const auto& res : items) {
        list.append(reservationToMap(res));
    }
    return list;
}

QVariantList HotelBridge::rooms() const {
    QVariantList list;
    const auto& items = m_system.getRooms();
    list.reserve(static_cast<int>(items.size()));

    for (const auto& room : items) {
        list.append(roomToMap(*room));
    }
    return list;
}

/* ---------- Menu 3: search ---------- */

QVariantMap HotelBridge::searchReservation(int id) const {
    const Reservation* found = m_system.findReservationById(id);
    if (found == nullptr) {
        return QVariantMap();
    }
    return reservationToMap(*found);
}

QVariantList HotelBridge::searchReservationsByName(const QString& name) const {
    QVariantList list;
    const std::string needle = name.trimmed().toStdString();

    for (const auto& res : m_system.getReservations()) {
        if (res.getGuest().matchesName(needle)) {
            list.append(reservationToMap(res));
        }
    }
    return list;
}

/* ---------- Menu 1: create ---------- */

bool HotelBridge::createReservation(const QString& firstName,
                                    const QString& lastName,
                                    const QString& phone,
                                    int capacity,
                                    int nights,
                                    int tier) {
    std::string error;
    const int id = m_system.createReservation(
        firstName.trimmed().toStdString(),
        lastName.trimmed().toStdString(),
        phone.trimmed().toStdString(),
        capacity,
        nights,
        tier,
        error);

    if (id < 0) {
        setMessage(QString::fromStdString(error), true);
        return false;
    }

    setMessage(QStringLiteral("Reservation #%1 created successfully.").arg(id), false);
    emit reservationCreated(id);
    emit dataChanged();

    if (tier == 3) {
        updateVipState(true, true);
    }

    return true;
}

/* ---------- Menu 4: modify ---------- */

bool HotelBridge::modifyReservation(int id, int nights, int tier) {
    std::string error;
    const bool ok = m_system.modifyReservation(id, nights, tier, error);
    if (!ok) {
        setMessage(QString::fromStdString(error), true);
        return false;
    }

    setMessage(QStringLiteral("Reservation #%1 updated.").arg(id), false);
    emit dataChanged();

    if (tier == 3) {
        updateVipState(true, true);
    }

    return true;
}

bool HotelBridge::updateGuestContact(int id, const QString& phone) {
    std::string error;
    const bool ok = m_system.updateGuestContact(id, phone.trimmed().toStdString(), error);
    if (!ok) {
        setMessage(QString::fromStdString(error), true);
        return false;
    }

    setMessage(QStringLiteral("Reservation #%1 contact updated.").arg(id), false);
    emit dataChanged();
    return true;
}

/* ---------- Menu 5: delete/release ---------- */

bool HotelBridge::deleteReservation(int id) {
    std::string error;
    const bool ok = m_system.deleteReservation(id, error);
    if (!ok) {
        setMessage(QString::fromStdString(error), true);
        return false;
    }

    setMessage(QStringLiteral("Reservation #%1 cancelled and room released.").arg(id), false);
    emit dataChanged();
    return true;
}

/* ---------- Menu 6: swap rooms ---------- */

bool HotelBridge::swapRooms(int idA, int idB, bool enforceCapacity) {
    std::string error;
    const bool ok = m_system.swapRooms(idA, idB, enforceCapacity, error);
    if (!ok) {
        setMessage(QString::fromStdString(error), true);
        return false;
    }

    setMessage(QStringLiteral("Rooms swapped between reservations #%1 and #%2.").arg(idA).arg(idB), false);
    emit dataChanged();
    return true;
}

/* ---------- Menu 7: statistics ---------- */

QVariantMap HotelBridge::statistics() const {
    QVariantMap map;
    map["totalRooms"] = static_cast<int>(m_system.getRooms().size());
    map["occupiedRooms"] = m_system.occupiedCount();
    map["availableRooms"] = m_system.availableCount();
    map["activeReservations"] = static_cast<int>(m_system.getReservations().size());
    map["occupancyRate"] = m_system.occupancyRate();
    map["totalRevenue"] = m_system.totalRevenue();
    return map;
}

/* ---------- Menu 8: floor filter ---------- */

QVariantList HotelBridge::roomsOnFloor(int floorNumber) const {
    QVariantList list;
    const std::vector<Room*> filtered = m_system.roomsOnFloor(floorNumber);
    list.reserve(static_cast<int>(filtered.size()));

    for (const Room* room : filtered) {
        if (room != nullptr) {
            list.append(roomToMap(*room));
        }
    }
    return list;
}

/* ---------- UI/animation helpers ---------- */

void HotelBridge::selectTier(int tier) {
    const bool isVip = (tier == 3);
    updateVipState(isVip, isVip);

    if (isVip) {
        setMessage(QStringLiteral("VIP / Royal tier selected."), false);
    } else if (tier == 2) {
        setMessage(QStringLiteral("Gold / Club tier selected."), false);
    } else {
        setMessage(QStringLiteral("Silver / Comfort tier selected."), false);
    }
}

void HotelBridge::triggerGreeting() {
    emit managerAnimationTriggered(QStringLiteral("greeting"));
}
