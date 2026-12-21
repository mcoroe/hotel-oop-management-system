#pragma once

#include <string>
#include <vector>
#include <memory>
#include <algorithm>
#include <cctype>

// ============================================================
// Domain core (same OOP rules as console deliverable)
// Kept in C++ so QML does not duplicate business rules.
// ============================================================

/* ============================================================
 * Room base class (abstraction + polymorphism)
 * ============================================================ */
class Room {
protected:
    int roomNumber;
    int floor;
    double baseRatePerNight;
    bool occupied;

public:
    /* Default constructor. */
    Room()
        : roomNumber(0), floor(1), baseRatePerNight(0.0), occupied(false) {}

    /* Parameterized constructor with validation. */
    Room(int number, int floorNum, double rate)
        : roomNumber(0), floor(1), baseRatePerNight(1.0), occupied(false) {
        if (number > 0) {
            roomNumber = number;
        }
        setFloor(floorNum);
        setBaseRatePerNight(rate);
    }

    /* Virtual destructor for safe polymorphic deletion. */
    virtual ~Room() = default;

    /* Getters. */
    int getRoomNumber() const { return roomNumber; }
    int getFloor() const { return floor; }
    double getBaseRatePerNight() const { return baseRatePerNight; }
    bool isOccupied() const { return occupied; }

    /* Validated setters. */
    void setFloor(int floorNum) {
        if (floorNum >= 1 && floorNum <= 50) {
            floor = floorNum;
        }
    }

    void setBaseRatePerNight(double rate) {
        if (rate > 0.0) {
            baseRatePerNight = rate;
        }
    }

    /* Functional methods. */
    bool occupy() {
        if (occupied) {
            return false;
        }
        occupied = true;
        return true;
    }

    void release() {
        occupied = false;
    }

    bool isOnFloor(int floorNum) const {
        return floor == floorNum;
    }

    /* Polymorphic interface. */
    virtual int capacity() const = 0;

    virtual double calculateStayCost(int nights) const {
        if (nights < 1) {
            return 0.0;
        }
        return baseRatePerNight * static_cast<double>(nights);
    }

    /* Overloaded method: stay cost plus optional extra fee. */
    double calculateStayCost(int nights, double extraFee) const {
        if (nights < 1) {
            return 0.0;
        }
        const double safeExtra = (extraFee > 0.0) ? extraFee : 0.0;
        return calculateStayCost(nights) + safeExtra;
    }

    virtual std::string typeName() const = 0;
};

/* ============================================================
 * Derived room types (public inheritance + overriding)
 * ============================================================ */
class SingleRoom : public Room {
private:
    bool hasDesk;
    bool hasWifi;

public:
    /* Default constructor. */
    SingleRoom()
        : Room(), hasDesk(true), hasWifi(true) {}

    /* Parameterized constructor. */
    SingleRoom(int number, int floorNum, double rate = 80.0, bool desk = true, bool wifi = true)
        : Room(number, floorNum, rate), hasDesk(desk), hasWifi(wifi) {}

    int capacity() const override { return 1; }

    double calculateStayCost(int nights) const override {
        return Room::calculateStayCost(nights);
    }

    std::string typeName() const override { return "Single"; }

    /* Functional method specific to this room type. */
    void setAmenities(bool desk, bool wifi) {
        hasDesk = desk;
        hasWifi = wifi;
    }

    bool deskAvailable() const { return hasDesk; }
    bool wifiAvailable() const { return hasWifi; }
};

class DoubleRoom : public Room {
private:
    bool hasBalcony;
    int bedCount;

public:
    /* Default constructor. */
    DoubleRoom()
        : Room(), hasBalcony(true), bedCount(2) {}

    /* Parameterized constructor. */
    DoubleRoom(int number, int floorNum, double rate = 130.0, bool balcony = true, int beds = 2)
        : Room(number, floorNum, rate),
          hasBalcony(balcony),
          bedCount(beds > 0 ? beds : 1) {}

    int capacity() const override { return 2; }

    double calculateStayCost(int nights) const override {
        return Room::calculateStayCost(nights) * 1.05;
    }

    std::string typeName() const override { return "Double"; }

    /* Functional method specific to this room type. */
    void upgradeBalcony() {
        hasBalcony = true;
    }

    bool balconyAvailable() const { return hasBalcony; }
    int getBedCount() const { return bedCount; }
};

class QuadRoom : public Room {
private:
    int bathroomCount;
    bool hasKitchenette;

public:
    /* Default constructor. */
    QuadRoom()
        : Room(), bathroomCount(2), hasKitchenette(true) {}

    /* Parameterized constructor. */
    QuadRoom(int number, int floorNum, double rate = 220.0, int bathrooms = 2, bool kitchenette = true)
        : Room(number, floorNum, rate),
          bathroomCount(bathrooms > 0 ? bathrooms : 1),
          hasKitchenette(kitchenette) {}

    int capacity() const override { return 4; }

    double calculateStayCost(int nights) const override {
        return Room::calculateStayCost(nights) * 1.10;
    }

    std::string typeName() const override { return "Quad"; }

    /* Functional method specific to this room type. */
    void setBathroomCount(int count) {
        if (count > 0) {
            bathroomCount = count;
        }
    }

    int getBathroomCount() const { return bathroomCount; }
    bool kitchenetteAvailable() const { return hasKitchenette; }
};

/* ============================================================
 * MembershipCard (composition target; NEVER inherited by Guest)
 * ============================================================ */
class MembershipCard {
private:
    std::string tierName;
    double discountRate;
    std::string perks;

public:
    /* Default constructor (Silver / Comfort). */
    MembershipCard()
        : tierName("Silver / Comfort"),
          discountRate(0.05),
          perks("Lounge access, basic support") {}

    /* Parameterized constructor by tier choice. */
    explicit MembershipCard(int tierChoice) {
        applyTier(tierChoice);
    }

    /* Getters. */
    std::string getTierName() const { return tierName; }
    double getDiscountRate() const { return discountRate; }
    std::string getPerks() const { return perks; }

    /* Functional methods. */
    void applyTier(int tierChoice) {
        if (tierChoice == 3) {
            tierName = "VIP / Royal";
            discountRate = 0.25;
            perks = "All facilities, flexible check-in/out, top priority";
        } else if (tierChoice == 2) {
            tierName = "Gold / Club";
            discountRate = 0.15;
            perks = "Pool, gym, standard breakfast";
        } else {
            tierName = "Silver / Comfort";
            discountRate = 0.05;
            perks = "Lounge access, basic support";
        }
    }

    double applyDiscount(double amount) const {
        if (amount <= 0.0) {
            return 0.0;
        }
        return amount * (1.0 - discountRate);
    }

    std::string summary() const {
        return tierName + " (" + std::to_string(static_cast<int>(discountRate * 100.0)) + "% off)";
    }
};

/* ============================================================
 * Guest (encapsulated entity; no membership inheritance)
 * ============================================================ */
class Guest {
private:
    std::string firstName;
    std::string lastName;
    std::string phone;

public:
    /* Default constructor. */
    Guest()
        : firstName("Unknown"), lastName("Guest"), phone("0000000") {}

    /* Parameterized constructor with validation. */
    Guest(const std::string& first, const std::string& last, const std::string& phoneNum)
        : firstName("Unknown"), lastName("Guest"), phone("0000000") {
        setFirstName(first);
        setLastName(last);
        setPhone(phoneNum);
    }

    /* Getters. */
    std::string getFirstName() const { return firstName; }
    std::string getLastName() const { return lastName; }
    std::string getPhone() const { return phone; }

    /* Validated setters. */
    void setFirstName(const std::string& first) {
        if (!first.empty()) {
            firstName = first;
        }
    }

    void setLastName(const std::string& last) {
        if (!last.empty()) {
            lastName = last;
        }
    }

    void setPhone(const std::string& phoneNum) {
        if (phoneNum.size() >= 7) {
            phone = phoneNum;
        }
    }

    /* Functional methods. */
    std::string fullName() const {
        return firstName + " " + lastName;
    }

    void updateContact(const std::string& newPhone) {
        setPhone(newPhone);
    }

    bool matchesName(const std::string& query) const {
        auto lower = [](std::string s) {
            std::transform(s.begin(), s.end(), s.begin(),
                           [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
            return s;
        };
        const std::string hay = lower(fullName());
        const std::string needle = lower(query);
        if (needle.empty()) {
            return false;
        }
        return hay.find(needle) != std::string::npos;
    }
};

/* ============================================================
 * Reservation (composition/aggregation: Guest + Room* + MembershipCard)
 * ============================================================ */
class Reservation {
private:
    int id;
    Guest guest;
    Room* room;              /* Association/aggregation: HotelSystem owns room lifetime. */
    int nights;
    MembershipCard card;     /* Composition: card is part of the reservation. */

public:
    /* Parameterized constructor. */
    Reservation(int resId, const Guest& g, Room* r, int stayNights, const MembershipCard& c)
        : id(resId), guest(g), room(r), nights(stayNights > 0 ? stayNights : 1), card(c) {}

    /* Getters. */
    int getId() const { return id; }
    Guest& getGuest() { return guest; }
    const Guest& getGuest() const { return guest; }
    Room* getRoom() const { return room; }
    int getNights() const { return nights; }
    MembershipCard& getCard() { return card; }
    const MembershipCard& getCard() const { return card; }

    /* Functional methods. */
    void setRoom(Room* newRoom) {
        room = newRoom;
    }

    void setNights(int newNights) {
        if (newNights > 0) {
            nights = newNights;
        }
    }

    void changeTier(int tierChoice) {
        card.applyTier(tierChoice);
    }

    double calculateTotal() const {
        if (room == nullptr) {
            return 0.0;
        }
        /* Polymorphic call through Room* (virtual calculateStayCost). */
        const double baseTotal = room->calculateStayCost(nights);
        return card.applyDiscount(baseTotal);
    }
};

/* ============================================================
 * HotelSystem (owns rooms + reservations, business operations)
 * ============================================================ */
class HotelSystem {
private:
    std::vector<std::unique_ptr<Room>> rooms;
    std::vector<Reservation> reservations;
    int nextReservationId;

    /* Seed initial inventory (1/2/4 capacities across floors). */
    void seedRooms() {
        rooms.push_back(std::make_unique<SingleRoom>(101, 1, 80.0, true, true));
        rooms.push_back(std::make_unique<SingleRoom>(102, 1, 85.0, true, true));
        rooms.push_back(std::make_unique<DoubleRoom>(201, 2, 130.0, true, 2));
        rooms.push_back(std::make_unique<DoubleRoom>(202, 2, 135.0, false, 2));
        rooms.push_back(std::make_unique<QuadRoom>(301, 3, 220.0, 2, true));
        rooms.push_back(std::make_unique<QuadRoom>(401, 4, 240.0, 2, true));
    }

    int findReservationIndexById(int id) const {
        for (size_t i = 0; i < reservations.size(); ++i) {
            if (reservations[i].getId() == id) {
                return static_cast<int>(i);
            }
        }
        return -1;
    }

public:
    /* Constructor. */
    HotelSystem() : nextReservationId(1001) {
        seedRooms();
    }

    /* Collection accessors. */
    const std::vector<std::unique_ptr<Room>>& getRooms() const { return rooms; }
    const std::vector<Reservation>& getReservations() const { return reservations; }

    /* Room lookup by capacity (first available). */
    Room* findAvailableRoomByCapacity(int cap) {
        for (auto& r : rooms) {
            if (!r->isOccupied() && r->capacity() == cap) {
                return r.get();
            }
        }
        return nullptr;
    }

    /* Room lookup by room number. */
    Room* findRoomByNumber(int roomNumber) {
        for (auto& r : rooms) {
            if (r->getRoomNumber() == roomNumber) {
                return r.get();
            }
        }
        return nullptr;
    }

    /* Reservation lookup. */
    const Reservation* findReservationById(int id) const {
        const int idx = findReservationIndexById(id);
        if (idx < 0) {
            return nullptr;
        }
        return &reservations[static_cast<size_t>(idx)];
    }

    /* Create reservation (CRUD: create). */
    int createReservation(const std::string& first,
                          const std::string& last,
                          const std::string& phone,
                          int capacity,
                          int nights,
                          int tier,
                          std::string& errorOut) {
        if (first.empty() || last.empty()) {
            errorOut = "First and last name are required.";
            return -1;
        }
        if (phone.size() < 7) {
            errorOut = "Phone number must have at least 7 characters.";
            return -1;
        }
        if (!(capacity == 1 || capacity == 2 || capacity == 4)) {
            errorOut = "Capacity must be 1, 2, or 4.";
            return -1;
        }
        if (nights < 1 || nights > 365) {
            errorOut = "Nights must be between 1 and 365.";
            return -1;
        }
        if (tier < 1 || tier > 3) {
            errorOut = "Tier must be 1 (Silver), 2 (Gold), or 3 (VIP).";
            return -1;
        }

        Room* room = findAvailableRoomByCapacity(capacity);
        if (room == nullptr) {
            errorOut = "No available room for the selected capacity.";
            return -1;
        }
        if (!room->occupy()) {
            errorOut = "Selected room could not be occupied.";
            return -1;
        }

        Guest guest(first, last, phone);
        MembershipCard card(tier);
        reservations.emplace_back(nextReservationId++, guest, room, nights, card);
        errorOut.clear();
        return reservations.back().getId();
    }

    /* Modify reservation (CRUD: update). */
    bool modifyReservation(int id, int nights, int tier, std::string& errorOut) {
        const int idx = findReservationIndexById(id);
        if (idx == -1) {
            errorOut = "Reservation not found.";
            return false;
        }
        if (nights < 1 || nights > 365) {
            errorOut = "Nights must be between 1 and 365.";
            return false;
        }
        if (tier < 1 || tier > 3) {
            errorOut = "Tier must be 1 (Silver), 2 (Gold), or 3 (VIP).";
            return false;
        }

        reservations[static_cast<size_t>(idx)].setNights(nights);
        reservations[static_cast<size_t>(idx)].changeTier(tier);
        errorOut.clear();
        return true;
    }

    /* Update guest contact (CRUD: update). */
    bool updateGuestContact(int id, const std::string& phone, std::string& errorOut) {
        const int idx = findReservationIndexById(id);
        if (idx == -1) {
            errorOut = "Reservation not found.";
            return false;
        }
        if (phone.size() < 7) {
            errorOut = "Phone number must have at least 7 characters.";
            return false;
        }

        reservations[static_cast<size_t>(idx)].getGuest().updateContact(phone);
        errorOut.clear();
        return true;
    }

    /* Delete reservation and release room (CRUD: delete). */
    bool deleteReservation(int id, std::string& errorOut) {
        const int idx = findReservationIndexById(id);
        if (idx == -1) {
            errorOut = "Reservation not found.";
            return false;
        }

        Room* room = reservations[static_cast<size_t>(idx)].getRoom();
        if (room != nullptr) {
            room->release();
        }
        reservations.erase(reservations.begin() + idx);
        errorOut.clear();
        return true;
    }

    /* Object interaction: swap/transfer rooms between two reservations. */
    bool swapRooms(int idA, int idB, bool enforceCapacity, std::string& errorOut) {
        const int idxA = findReservationIndexById(idA);
        const int idxB = findReservationIndexById(idB);

        if (idxA == -1 || idxB == -1 || idxA == idxB) {
            errorOut = "Two different valid reservation IDs are required.";
            return false;
        }

        Room* roomA = reservations[static_cast<size_t>(idxA)].getRoom();
        Room* roomB = reservations[static_cast<size_t>(idxB)].getRoom();
        if (roomA == nullptr || roomB == nullptr) {
            errorOut = "Both reservations must have assigned rooms.";
            return false;
        }

        if (enforceCapacity && roomA->capacity() != roomB->capacity()) {
            errorOut = "Capacity mismatch: cannot swap rooms with different capacities when enforcement is on.";
            return false;
        }

        reservations[static_cast<size_t>(idxA)].setRoom(roomB);
        reservations[static_cast<size_t>(idxB)].setRoom(roomA);
        errorOut.clear();
        return true;
    }

    /* Statistics/calculations. */
    int occupiedCount() const {
        int count = 0;
        for (const auto& r : rooms) {
            if (r->isOccupied()) {
                ++count;
            }
        }
        return count;
    }

    int availableCount() const {
        return static_cast<int>(rooms.size()) - occupiedCount();
    }

    double totalRevenue() const {
        double total = 0.0;
        for (const auto& res : reservations) {
            total += res.calculateTotal();
        }
        return total;
    }

    double occupancyRate() const {
        if (rooms.empty()) {
            return 0.0;
        }
        return (static_cast<double>(occupiedCount()) / static_cast<double>(rooms.size())) * 100.0;
    }

    /* Floor filter/system-specific query. */
    std::vector<Room*> roomsOnFloor(int floorNum) const {
        std::vector<Room*> result;
        for (const auto& r : rooms) {
            if (r->isOnFloor(floorNum)) {
                result.push_back(r.get());
            }
        }
        return result;
    }
};
