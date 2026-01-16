# Habit Tracker (UIKit)

A simple habit tracking app built entirely with **programmatic UIKit**, focusing on clean state management, UI updates, and persistence.

---

##  Features

- Habit list built with `UITableView` and a custom `UITableViewCell`
- Add, edit, delete habits
- Toggle completion state with animated row updates
- Detail screen with dependency injection
- Swipe actions (Edit / Delete)
- Filter habits (All / Active / Completed)
- Empty state handling
- Persistent storage using `Codable` and `UserDefaults`
- Fully programmatic Auto Layout (no Storyboards)

---

##  Architecture & Concepts

- Single source of truth for application state
- State-driven UI updates (`insertRows`, `deleteRows`, `reloadRows`)
- Clear separation between UI and data logic
- Safe data flow between screens using closures
- Reuse-safe custom table view cells
- Manual control over UI updates (UIKit is not automatic)

---

## Tech Stack

- UIKit (Programmatic)
- Auto Layout (`NSLayoutConstraint`)
- UITableView
- UINavigationController
- UserDefaults + Codable

---

##  Purpose

This project was built to practice **UIKit fundamentals**, including table view management, navigation flow, state-driven UI updates, and persistence — without relying on Storyboards.

