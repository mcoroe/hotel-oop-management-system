#pragma once

#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QString>

#include "hotelcore.h"

/* ============================================================
 * HotelBridge
 * QObject facade exposing HotelSystem to QML.
 * All business/validation logic stays in C++ (HotelSystem/core).
 * QML only renders state and invokes these methods.
 * ============================================================ */
class HotelBridge : public QObject {
    Q_OBJECT

    /* Exposed state for QML bindings. */
    Q_PROPERTY(int reservationCount READ reservationCount NOTIFY dataChanged)
    Q_PROPERTY(int occupiedRooms READ occupiedRooms NOTIFY dataChanged)
    Q_PROPERTY(int availableRooms READ availableRooms NOTIFY dataChanged)
    Q_PROPERTY(double occupancyRate READ occupancyRate NOTIFY dataChanged)
    Q_PROPERTY(double totalRevenue READ totalRevenue NOTIFY dataChanged)
    Q_PROPERTY(bool vipActive READ vipActive NOTIFY vipActiveChanged)
    Q_PROPERTY(QString lastMessage READ lastMessage NOTIFY messageChanged)

public:
    explicit HotelBridge(QObject* parent = nullptr);

    /* Property getters. */
    int reservationCount() const;
    int occupiedRooms() const;
    int availableRooms() const;
    double occupancyRate() const;
    double totalRevenue() const;
    bool vipActive() const;
    QString lastMessage() const;

    /* Menu 2: list/model data for reservations and rooms. */
    Q_INVOKABLE QVariantList reservations() const;
    Q_INVOKABLE QVariantList rooms() const;

    /* Menu 3: search. */
    Q_INVOKABLE QVariantMap searchReservation(int id) const;
    Q_INVOKABLE QVariantList searchReservationsByName(const QString& name) const;

    /* Menu 1: create reservation/guest. */
    Q_INVOKABLE bool createReservation(const QString& firstName,
                                       const QString& lastName,
                                       const QString& phone,
                                       int capacity,
                                       int nights,
                                       int tier);

    /* Menu 4: modify reservation. */
    Q_INVOKABLE bool modifyReservation(int id, int nights, int tier);
    Q_INVOKABLE bool updateGuestContact(int id, const QString& phone);

    /* Menu 5: delete reservation and release room. */
    Q_INVOKABLE bool deleteReservation(int id);

    /* Menu 6: interact two reservations (swap rooms, optional capacity check). */
    Q_INVOKABLE bool swapRooms(int idA, int idB, bool enforceCapacity);

    /* Menu 7: calculations/statistics. */
    Q_INVOKABLE QVariantMap statistics() const;

    /* Menu 8: system-specific feature (filter/inspect rooms by floor). */
    Q_INVOKABLE QVariantList roomsOnFloor(int floorNumber) const;

    /* UI/animation helpers. */
    Q_INVOKABLE void selectTier(int tier);
    Q_INVOKABLE void triggerGreeting();

signals:
    /* Required signals. */
    void reservationCreated(int reservationId);
    void vipTierSelected(bool active);
    void managerAnimationTriggered(const QString& animationName);
    void errorOccurred(const QString& message);

    /* State/feedback signals. */
    void dataChanged();
    void vipActiveChanged();
    void messageChanged();
    void infoOccurred(const QString& message);

private:
    /* Internal helpers. */
    QVariantMap reservationToMap(const Reservation& res) const;
    QVariantMap roomToMap(const Room& room) const;
    void setMessage(const QString& msg, bool isError = false);
    void updateVipState(bool active, bool emitCelebration);

    HotelSystem m_system;
    bool m_vipActive = false;
    QString m_lastMessage;
};
