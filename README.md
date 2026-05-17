# Ad Campaign Performance Dashboard

![Flutter](https://img.shields.io/badge/Flutter-3.38.5-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.10.4-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-State%20Management-blue?style=for-the-badge)

A production-grade, highly polished Flutter application designed to monitor digital advertising campaigns. It features real-time anomaly detection, interactive data visualizations, predictive ML forecasting, and seamless dynamic theming. 

This project strictly adheres to **Clean Architecture** principles and was built to perfectly translate high-fidelity Figma designs into pixel-perfect Flutter UI.

---

## 📱 Core Features

* **Campaign Management:** View, search, and dynamically filter campaigns by status (All, Active, Paused). Features a custom Cupertino-style pull-to-refresh with a bespoke gradient loader.
* **Predictive ML Forecasting:** Detailed campaign performance screens featuring highly customized `fl_chart` line graphs. Merges 30-day historical CTR data with a 7-day predictive forecast, complete with custom bounding lines, date scaling, and gradient fills.
* **Spend Analytics Dashboard:** Interactive data visualization screen featuring animated donut charts to break down spend distribution across Search, Social, and Display channels, alongside interactive date-range toggles.
* **Real-Time Anomaly Alerts:** A background polling engine (`StateNotifier`) that checks for campaign spikes or drops every 30 seconds, triggering native system-level push notifications and populating a color-coded alert dashboard.
* **Persistent Dynamic Theming:** A global application shell utilizing a custom Drawer, allowing users to toggle between Light, Dark, and System themes. Theme preferences are persisted locally using `SharedPreferences`.

---

## 🏗️ Architecture & Tech Stack

The application enforces a strict separation of concerns, ensuring business logic is entirely decoupled from the UI (`build` methods contain no business logic).

### Environment
* **Flutter SDK:** `v3.38.5` (Utilizes the Impeller rendering engine for buttery-smooth chart animations).
* **Dart SDK:** `v3.10.4`

### Key Libraries
* **State Management:** [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod)
    * `FutureProvider` for asynchronous API caching.
    * `StateNotifier` for the anomaly polling loop and theme persistence.
    * `StateProvider` for synchronous UI updates (Search filtering, Date toggles).
* **Networking:** [`dio`](https://pub.dev/packages/dio) configured with custom timeouts, try/catch wrappers, and robust error handling to gracefully manage flaky endpoints.
* **Data Visualization:** [`fl_chart`](https://pub.dev/packages/fl_chart) customized heavily to match non-standard Figma requirements (dashed borders, custom axis sizing, flush top-border legends).
* **Native Device Integration:** [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) for localized push alerts (configured with Android 13+ `POST_NOTIFICATIONS` permissions).
* **Local Storage:** [`shared_preferences`](https://pub.dev/packages/shared_preferences) for offline caching of user theme configurations.

---

## 🧠 Technical Decisions & Problem Solving

1.  **Resilient Data Parsing:** The mock API occasionally returns inconsistent data structures (e.g., missing audience fields, numeric values formatted as strings). The data models (`fromJson` factories) were engineered with aggressive `tryParse` fallbacks and dynamic formatting to ensure zero crashes.
2.  **Global Shell Architecture:** Instead of duplicating Scaffolds across tabs, the app utilizes a `MainLayoutScreen` parent wrapper. This provides a single global App Drawer and AppBar, ensuring transitions between tabs are seamless without "double AppBar" rendering.
3.  **fl_chart Overrides:** To achieve the designer's exact vision, default `fl_chart` behaviors were overridden. Flexbox math was used to perfectly align custom HTML-style dimension lines (`<-- Historical --> x <-- Forecast -->`) flush against the top of the chart bounding box.
4.  **Static Data "Live" Simulation:** Because the backend relies on static mock data, the anomaly polling engine dynamically assigns unique timestamps to incoming payloads, creating a realistic "live feed" experience (e.g., "Just now", "30s ago") inside the UI.

---

## 🚀 Setup & Installation

### Prerequisites
Make sure you have Flutter installed and running on the stable channel (preferably v3.38.5 or higher).

### Run Instructions
1.  Clone the repository to your local machine.
2.  Open your terminal in the project root directory.
3.  Run the following commands to ensure a clean build state and fetch dependencies:
    ```bash
    flutter clean
    flutter pub get
    ```
4.  Run the app on your preferred emulator or physical device:
    ```bash
    flutter run
    ```
    *(To compile a release APK optimized for Impeller, run `flutter build apk --release`)*

### ⚠️ Important Note on Notifications
Upon the first launch on Android 13+ (API level 33+) devices, the app will request system permission to post notifications. **Please accept this prompt** to enable the real-time anomaly push alerts simulated by the 30-second background polling loop.

---

## 🧪 Testing

The project includes unit tests focusing on robust model parsing. You can run the test suite to verify that the API fallbacks correctly map missing/malformed JSON payloads:

```bash
flutter test