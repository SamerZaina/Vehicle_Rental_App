# 🚗 Vehicle Rental Flutter App - Rento App

## 📌 Project Overview

  ![Admin Dashboard](assets/mockups/general_view.png)
This project implements a **cross-platform Vehicle Rental Mobile Application (MVP)** using **Flutter, GetX, and Dio**.
**Customers** can browse agencies and their vehicles, and **agencies** can manage their profile and add vehicles. The backend is a separate Laravel project.

The interface is in Arabic (right to left). This is an **MVP in progress**: see [Status](#-status) for what works today.

---

## ✅ Status

**Connected to the backend**

* Customer and agency registration, email login and logout
* Browsing agencies and their vehicles
* Customer profile and agency profile
* Agency home statistics, vehicle list with filters, and adding a vehicle
* Light and dark themes that follow the device setting

**Screens only (not connected yet)**

* Booking dates, checkout and payment method selection
* Wishlist and the sample cars on the customer home screen
* Forgot password, and the Google and Facebook buttons

**Planned**

* Booking and payment requests, booking history, ratings and reviews
* Editing, deleting and deactivating vehicles
* Email verification, notifications and a theme switch

---

## 👤 Actors & Roles

* **Customer:** browses agencies and vehicles, manages a profile
* **Agency:** adds vehicles, manages the agency profile
* **Admin:** handled on the backend side, not part of this app

---

## 🏗️ App Architecture

* **Frontend:** Flutter, Dart
* **Backend:** Laravel PHP
* **Database:** PostgreSQL
* **State Management:** GetX
* **Networking / API Calls:** Dio
* **Authentication:** Email and password with token

---

## ⚙️ Technologies Used

* Flutter / Dart
* GetX (state management & routing)
* Dio (HTTP client & API integration)
* Laravel PHP
* PostgreSQL
* Git / GitHub

---

## 📂 Project Structure

```
Vehicle_Rental_App/
│
├── lib/
│   ├── agency/               # Agency-related screens & logic
│   ├── bindings/             # GetX bindings for dependency injection
│   ├── core/                 # Core utilities & constants
│   ├── customer/             # Customer-related screens & logic
│   ├── model/                # Data models
│   ├── screens/              # Shared screens
│   ├── utils/                # Helper functions
│   ├── widgets/              # Reusable widgets
│   ├── app.dart              # Main app configuration
│   ├── app_start_controller.dart  # App initialization with GetX
│   └── main.dart             # Entry point
├── assets/                   # Images, icons, fonts, mockups
├── android/                  # Android project files
├── ios/                      # iOS project files
├── integration_test/         # Login and registration flow test
├── pubspec.yaml              # Project dependencies
├── pubspec.lock
├── LICENSE
└── README.md
```

---

## 🎨 Mockups

* **Customer Home Screen**
  ![Customer Home](assets/mockups/customer_home.png)

* **Agency Dashboard**
  ![Agency Vehicles](assets/mockups/agency_vehicles.png)

* **Booking Flow**
  ![Booking Flow](assets/mockups/booking_flow.png)


---

## ▶️ How to Run

### 1️⃣ Install Flutter

Follow the official guide: [Flutter Installation](https://flutter.dev/docs/get-started/install)

### 2️⃣ Install dependencies

```bash
flutter pub get
```

### 3️⃣ Configure Backend

Set `baseUrl` in `lib/core/api_constants.dart` to your Laravel API URL. The default, `http://10.0.2.2:8000/api`, reaches your computer from the Android emulator only.

### 4️⃣ Run App

```bash
flutter run
```

---

## 📚 MVP Context

This project is developed as a **Minimum Viable Product (MVP)** to validate the core ideas of a vehicle rental application.

---

## 👤 Author

Samer Abu Zaina - 
Flutter & Mobile Developer

Roaa Abu Foul - 
Flutter & Mobile Developer

ALBaraa ALSaiqali - 
Backend Web Developer

---

## 🔗 Backend Repository

The backend system for this MVP is developed using **Laravel** and is available here:

👉 [Rento Car Rental Backend](https://github.com/ALBaraa2/Rento--Car-rental-backend)

The backend handles:

* Authentication & authorization  
* User and agency approval system  
* Vehicle management (CRUD operations)  
* Booking management  
* Admin dashboard operations  
* Database management (PostgreSQL)  

## ⭐ License

Released under the [MIT License](LICENSE).
