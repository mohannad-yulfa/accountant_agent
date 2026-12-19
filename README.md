<div align="center">

# AccountantAgent — المراقب المحاسبي

**Offline-First Flutter Companion App for Accounting & ERP Systems**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/GetX-Clean_Architecture-8E24AA?style=for-the-badge)](https://pub.dev/packages/get)
[![Backend](https://img.shields.io/badge/.NET_10_API-Port_8085-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](https://dotnet.microsoft.com)
[![UI Theme](https://img.shields.io/badge/Theme-Dark_%26_Light_Orange-F97316?style=for-the-badge)](#interactive-ui-showcase)

<br />

### 🎨 Interactive UI Showcase (All 36 Screens & States)
**[👉 Open Interactive UI Board (Live Preview)](https://mohannad-yulfa.github.io/accountant_agent/)**  
*(Includes Dark & Light themes · Arabic RTL & English LTR · Server Online & Offline states)*

</div>

---

## 📌 Overview

**AccountantAgent (المراقب المحاسبي)** is a cross-platform Flutter mobile application built with **Clean Architecture** and an **Offline-First** design. It connects to a local `.NET 10` companion API to provide business managers, sales representatives, and storekeepers with real-time financial visibility, risk alerts, barcode stocktaking, and field sales operations—without risking direct locks or corruption on third-party ERP databases (such as **Al-Idari** and **Al-Amin**).

---

## ✨ Key Features

| Module | Capabilities |
| :--- | :--- |
| **📊 Executive Dashboard** | Daily sales hero card, total receivables, low-stock alerts, KPI counters, and interactive charts (Area Line, Bar, Donut) with one-tap PNG capture. |
| **🎯 Smart Financial Radar** | Automated anomaly detection for high discounts, unposted invoices, stagnant customer debts, and configurable alert thresholds. |
| **📦 Materials & Inventory** | Instant search by name, SKU, or barcode; low-stock & out-of-stock filters; retail vs. wholesale pricing; and per-warehouse stock breakdown sheet. |
| **👥 Customers & Statements** | Full customer directory with Debit/Credit balances and detailed printable account statements. |
| **🧾 Invoices Ledger** | Filterable recent sales and returns ledger with itemized invoice details, discounts, and net totals. |
| **💼 Field Sales (Offline-First)** | Dedicated Sales Rep hub for creating sales orders and cash receipts offline, tracking rep custody, and syncing pending staging entries once reconnected. |
| **📷 Barcode Stocktake** | Multi-session warehouse stocktaking with live camera barcode scanning, system vs. counted variance tracking (surplus/deficit), and staging submission. |
| **📤 Multi-Format Export** | Export dashboards, statements, invoices, stocktakes, and charts directly to **PDF**, **CSV**, or **PNG** with custom storage management and sharing. |
| **🔐 Role-Based Access (RBAC)** | Tailored navigation shells for **Manager**, **Sales Rep**, and **Storekeeper**, protected by a Manager PIN lock. |
| **🌐 Dual Theme & Localization** | Native **Dark Orange** (`#0A0A0D` / `#F97316`) & **Light Orange** (`#F6F6F9` / `#F97316`) Material 3 themes with full **Arabic (RTL)** and **English (LTR)** support. |

---

## 🖥️ Interactive UI Showcase

All 18 screens across both **Dark** and **Light** modes (36 frames total at `390×844px`) are bundled in an interactive HTML showcase located at [`docs/index.html`](docs/index.html).

With the interactive toolbar, you can switch live between:
- **Theme:** All (36) · Dark Orange (18) · Light Orange (18)
- **Language & Direction:** Arabic (`RTL`) · English (`LTR`)
- **Server Connection State:** `Online` (Live `.NET` sync) · `Offline` (Local cache banner & pending sync indicators)
- **Print / Export:** Built-in print-ready PDF layout

### Screens Included in the UI Board
1. **Dashboard & Radar:** Dashboard (Online), Dashboard (Offline), Smart Financial Radar
2. **Core Accounting:** Materials & Stock, Warehouse Stock Sheet, Customers & Balances, Customer Statement, Invoices List, Invoice Details
3. **Field & Warehouse Ops:** Field Sales Hub, Sales Order Editor, Stocktake Sessions, Stocktake Counting, Barcode Scanner
4. **System & Modals:** Settings (Server Online), Settings (Server Offline), Export Report Dialog, Role Switcher & Manager PIN

---

## 🏗️ Architecture & Project Structure

The codebase follows **Feature-First Clean Architecture** (`data` / `domain` / `presentation`) with **GetX** for dependency injection, routing, and reactive state management:

```text
lib/
├── app/
│   ├── bindings/          # Dependency injection (InitialBinding)
│   └── routes/            # Named routes (AppRoutes)
├── core/
│   ├── config/            # Server host/port, RBAC roles, preferences, export storage
│   ├── local_db/          # Atomic local JSON snapshot cache (Offline-First)
│   ├── localization/      # Arabic & English translations (AppTranslations)
│   ├── network/           # Dio client, API endpoints & exception handling
│   ├── theme/             # AppPalette (Dark/Light Orange) & Material 3 AppTheme
│   ├── utils/             # Formatters, file saver, widget-to-PNG capture
│   └── widgets/           # Reusable charts, OfflineStatusBanner, export buttons
├── features/
│   ├── customers/         # Customers list & account statements
│   ├── dashboard/         # Executive KPIs, hero card & analytics
│   ├── export/            # PDF / CSV / PNG report export dialogs
│   ├── field_sales/       # Offline orders, receipts & rep custody
│   ├── invoices/          # Recent invoices & itemized details
│   ├── materials/         # Inventory catalog & warehouse stock sheet
│   ├── radar/             # Smart financial risk alerts
│   ├── settings/          # Server connection, sync trigger, theme, language & roles
│   ├── shell/             # Role-adaptive bottom navigation shell
│   └── stocktake/         # Inventory counting sessions & barcode scanner
└── main.dart
