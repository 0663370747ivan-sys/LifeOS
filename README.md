# LifeOS (Personal Life OS MVP)

This repository contains the complete SwiftUI source for **LifeOS**.

## File Tree
```
LifeOS/
  Info.plist
  LifeOSApp.swift
  Models/
    Insight.swift
    MoneyItem.swift
    Routine.swift
  Services/
    InsightEngine.swift
    NotificationManager.swift
    StoreKitManager.swift
  Utilities/
    DateHelpers.swift
    Limits.swift
    RoutineHelpers.swift
  ViewModels/
    MoneyEditorViewModel.swift
    RoutineEditorViewModel.swift
  Views/
    DashboardView.swift
    InsightsListView.swift
    MoneyEditorView.swift
    MoneyListView.swift
    OnboardingView.swift
    PaywallView.swift
    RoutineEditorView.swift
    RoutineListView.swift
    SettingsView.swift
    Components/
      EmptyStateView.swift
      InsightRowView.swift
      SummaryCardView.swift
```

## Xcode Setup (Swift 5.9+, iOS 17+)
1. Open Xcode 15.
2. **File → New → Project → iOS → App**.
3. Name the project **LifeOS**, Interface **SwiftUI**, Language **Swift**, and uncheck Core Data.
4. After the project is created, delete the auto-generated `ContentView.swift`.
5. In the Finder, open the project folder you just created.
6. Replace the contents of the `LifeOS/` folder with the files from this repo:
   - Copy the entire `LifeOS/` folder from this repository into your Xcode project folder.
   - In Xcode, right-click the `LifeOS` group and select **Add Files to "LifeOS"...**.
   - Add every file and folder from the repo’s `LifeOS/` directory.
7. In your Xcode target settings, set **Info.plist** to `LifeOS/Info.plist` if it isn't already.
8. Build and run on an iOS 17+ simulator or device.

## Notes
- StoreKit product IDs are placeholders: `lifeos.pro.monthly` and `lifeos.pro.yearly`.
- If StoreKit products are not configured, a **Demo Pro** toggle is available in Debug builds.
- Notifications are scheduled locally; no backend is required.
