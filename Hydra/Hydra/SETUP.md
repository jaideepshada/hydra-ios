# Hydra – Complete Setup Guide

## Overview
Hydra is a production-quality SwiftUI hydration tracking app for iOS 18+. This guide walks you through every step to get it running on your iPhone via Xcode.

---

## Prerequisites

- **Xcode 16+** (iOS 18 SDK)
- **macOS Sonoma 14+**
- **iPhone with iOS 18+** (for physical device testing with widgets + notifications)
- An **Apple Developer account** (free or paid) — free is fine for personal use

---

## Project Structure

```
Hydra/
├── Hydra/                          ← Main app target
│   ├── HydraApp.swift              ← @main entry point
│   ├── ContentView.swift           ← Root navigation
│   ├── Models/
│   │   ├── WaterEntry.swift        ← SwiftData model (single log entry)
│   │   ├── DailyLog.swift          ← SwiftData model (day aggregate)
│   │   └── UserSettings.swift      ← SwiftData model (preferences)
│   ├── ViewModels/
│   │   ├── DashboardViewModel.swift
│   │   └── AnalyticsViewModel.swift
│   ├── Views/
│   │   ├── Dashboard/
│   │   │   ├── DashboardView.swift
│   │   │   ├── QuickAddSection.swift   ← Also contains CustomAddSheet, TodayLogSection
│   │   │   └── StudyModeBanner.swift   ← Also contains GoalCelebrationView
│   │   ├── History/
│   │   │   └── HistoryView.swift       ← Also contains DayDetailView
│   │   ├── Analytics/
│   │   │   └── AnalyticsView.swift
│   │   ├── Settings/
│   │   │   └── SettingsView.swift      ← All editor sheets included
│   │   ├── Onboarding/
│   │   │   └── OnboardingView.swift
│   │   └── Components/
│   │       └── SharedComponents.swift
│   ├── Services/
│   │   ├── AppSettings.swift       ← Observable singleton
│   │   ├── HydrationService.swift  ← Business logic
│   │   ├── HapticService.swift     ← UIKit haptic wrapper
│   │   ├── WidgetSyncService.swift ← App Group sync
│   │   └── WidgetRefreshService.swift (in HapticService.swift)
│   ├── Notifications/
│   │   └── NotificationManager.swift
│   └── Extensions/
│       └── Extensions.swift
│
└── HydraWidgets/                   ← Widget extension target
    ├── HydraWidgets.swift          ← Widget bundle + timeline provider
    ├── Models/
    │   └── WidgetDataProvider.swift
    └── Views/
        ├── HydraHomeWidgetView.swift     ← Small + Medium
        └── HydraLockScreenView.swift     ← Lock screen variants
```

---

## Step-by-Step Xcode Setup

### 1. Create the Xcode Project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Fill in:
   - **Product Name:** `Hydra`
   - **Team:** Your Apple ID (add in Xcode Preferences if needed)
   - **Organization Identifier:** `com.yourname` (e.g. `com.rahul`)
   - **Bundle Identifier:** `com.yourname.hydra`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Storage:** SwiftData ✓
4. Click **Next**, choose a save location, click **Create**

---

### 2. Add All Source Files

Copy every `.swift` file from the provided source tree into the project:

- Drag-and-drop the files into the Xcode navigator under the correct group folders
- When prompted, make sure **"Add to target: Hydra"** is checked for main app files
- Create groups (folders) matching the structure above (right-click → New Group)

---

### 3. Add the Widget Extension

1. **File → New → Target**
2. Choose **Widget Extension**
3. Fill in:
   - **Product Name:** `HydraWidgets`
   - **Bundle Identifier:** `com.yourname.hydra.widgets`
   - **Include Configuration App Intent:** NO (uncheck)
4. Click **Finish** → When prompted "Activate scheme?" click **Activate**
5. Delete the auto-generated placeholder files in the new HydraWidgets group
6. Add the widget source files (HydraWidgets.swift, Views/, Models/) to the **HydraWidgets** target

---

### 4. Configure App Groups (Required for Widgets)

App Groups allow the widget extension to read data from the main app.

**In the main Hydra target:**
1. Select the **Hydra** project → **Hydra** target → **Signing & Capabilities**
2. Click **+ Capability** → Add **App Groups**
3. Click **+** under App Groups → Add: `group.com.yourname.hydra`
   *(Replace `yourname` with your actual identifier)*

**In the HydraWidgets target:**
1. Select the **HydraWidgets** target → **Signing & Capabilities**
2. Click **+ Capability** → Add **App Groups**
3. Select the same group: `group.com.yourname.hydra`

**Update the App Group ID in code:**
Open `HydraWidgets/Models/WidgetDataProvider.swift` and change:
```swift
static let appGroupID = "group.com.yourteam.hydra"
```
to match your actual identifier:
```swift
static let appGroupID = "group.com.yourname.hydra"
```

---

### 5. Configure Capabilities for Main Target

In **Hydra target → Signing & Capabilities**, add:

| Capability | Required For |
|---|---|
| **App Groups** | Widget data sharing |
| **Push Notifications** | Local notification support |
| **Background Modes** | (optional) background refresh |

---

### 6. Info.plist Permissions

Add these keys to `Hydra/Info.plist`:

```xml
<key>NSUserNotificationsUsageDescription</key>
<string>Hydra uses notifications to remind you to drink water throughout the day.</string>
```

For iOS 18+, the notification permission is requested at runtime via `UNUserNotificationCenter`. The app handles this in the onboarding flow and `NotificationManager.requestAuthorization()`.

---

### 7. URL Scheme (for Widget Deep Links)

1. Select **Hydra** target → **Info** tab
2. Scroll to **URL Types** → click **+**
3. Set:
   - **Identifier:** `com.yourname.hydra`
   - **URL Schemes:** `hydra`

This enables the widget's quick-add buttons to open the app and log water.

---

### 8. Select iPhone as Run Destination

1. In the Xcode toolbar, click the device selector (next to the ▶ play button)
2. Connect your iPhone via USB or use Wi-Fi pairing
3. Select your iPhone from the list
4. Trust the developer certificate on iPhone if prompted:
   - iPhone → **Settings → General → VPN & Device Management**
   - Tap your Developer App certificate → **Trust**

---

### 9. Build & Run

Press **⌘R** or click the **▶ Run** button.

The app will:
1. Launch on your iPhone
2. Show the onboarding flow (first launch only)
3. Request notification permissions
4. Be ready to use!

---

### 10. Add Widgets to Home/Lock Screen

**Home Screen Widget:**
1. Long-press your iPhone home screen
2. Tap **+** in the top-left
3. Search for **"Hydra"**
4. Choose Small or Medium size
5. Tap **Add Widget**

**Lock Screen Widget:**
1. Long-press the lock screen
2. Tap **Customize**
3. Tap the clock area for circular/inline widgets
4. Tap **+** → find Hydra

---

## Troubleshooting

### "No module named 'Charts'"
Charts is a built-in Apple framework on iOS 16+. Make sure your deployment target is iOS 18.0+:
- Hydra target → General → Minimum Deployments → iOS 18.0

### Widget shows no data
- Ensure both targets share the same App Group identifier
- Run the main app at least once to write initial data
- The widget refreshes every 30 minutes or when the app writes new data

### Notifications not firing
- Check **Settings → Notifications → Hydra** on device
- Make sure the app was granted notification permission during onboarding
- You can re-request permission in **Settings tab → Reminders**

### Build errors about SwiftData
SwiftData requires iOS 17+. Make sure your deployment target is iOS 18.0 in **Build Settings**.

### Widget "Package" not found
The `WidgetDataProvider.swift` file must be added to **both** targets:
- Select the file in navigator → in the right panel under **Target Membership**, check both **Hydra** and **HydraWidgets**

---

## Feature Notes

### Study Mode
- Toggle via the book icon in the Dashboard toolbar or in Settings
- Sends a repeating notification every ~90-120 minutes
- Notification includes: "Drink 500 ml" + "stretch for 2 minutes"
- One-tap "Log 500 ml 💧" action from the notification

### Streak System
- A streak day is counted when you meet the daily goal
- The streak resets if you miss a day (no gap tolerance)
- Best streak is preserved across resets

### Quick Add from Notification
- Tap "Log 250 ml" or "Log 500 ml" on any reminder notification
- The app deep-links and records the entry with source = `.notification`

---

## Required Permissions Summary

| Permission | Usage |
|---|---|
| Notifications | Daily water reminders + study mode |
| App Groups | Widget data sync |

No camera, location, contacts, or health data access required.

---

## Architecture Notes

- **MVVM** with SwiftUI's `@Observable`-friendly `@StateObject` / `@ObservedObject`
- **SwiftData** for persistence (replaces Core Data boilerplate)
- **WidgetKit** with shared App Group data bridge
- **NotificationManager** handles all `UNUserNotificationCenter` logic
- **HydrationService** is the single source of truth for data mutations
- No third-party dependencies

---

*Built with SwiftUI + SwiftData for iOS 18. Personal use only – no App Store submission required.*