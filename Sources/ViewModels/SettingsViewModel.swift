import Foundation
import SwiftUI

// MARK: - Settings ViewModel
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var preferences: AppPreferences
    @Published var notificationSettings: NotificationSettings
    @Published var showingResetAlert = false
    @Published var showingDataExport = false
    @Published var exportData: String?

    private let userDefaults = UserDefaults.standard
    private let preferencesKey = "appPreferences"
    private let notificationKey = "notificationSettings"

    init() {
        self.preferences = loadPreferences()
        self.notificationSettings = loadNotificationSettings()
    }

    // MARK: - Preferences

    func updateTheme(_ theme: AppTheme) {
        preferences.theme = theme
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func toggleNotifications() {
        preferences.notificationsEnabled.toggle()
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func setReminderTime(_ time: Date) {
        preferences.reminderTime = time
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func setCycleLengthDefault(_ length: Int) {
        preferences.cycleLengthDefault = max(21, min(45, length))
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func setPeriodLengthDefault(_ length: Int) {
        preferences.periodLengthDefault = max(3, min(10, length))
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func toggleDataSharing() {
        preferences.dataSharingConsent.toggle()
        preferences.lastUpdated = Date()
        savePreferences()
    }

    func setLanguage(_ code: String) {
        preferences.language = code
        preferences.lastUpdated = Date()
        savePreferences()
    }

    // MARK: - Notification Settings

    func toggleDailyReminder() {
        notificationSettings.dailyReminder.toggle()
        saveNotificationSettings()
    }

    func toggleFertileWindowAlert() {
        notificationSettings.fertileWindowAlert.toggle()
        saveNotificationSettings()
    }

    func togglePeriodPredictionAlert() {
        notificationSettings.periodPredictionAlert.toggle()
        saveNotificationSettings()
    }

    func setNotificationReminderTime(_ time: Date) {
        notificationSettings.reminderTime = time
        saveNotificationSettings()
    }

    // MARK: - Data Management

    func exportAllData() -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted

        var export: [String: Any] = [:]
        export["preferences"] = (try? encoder.encode(preferences)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
        export["notifications"] = (try? encoder.encode(notificationSettings)).flatMap { String(data: $0, encoding: .utf8) } ?? ""

        exportData = export.description
        showingDataExport = true
        return export.description
    }

    func resetAllData() {
        preferences = AppPreferences()
        notificationSettings = NotificationSettings()
        savePreferences()
        saveNotificationSettings()
        showingResetAlert = false
    }

    // MARK: - Persistence

    private func savePreferences() {
        if let encoded = try? JSONEncoder().encode(preferences) {
            userDefaults.set(encoded, forKey: preferencesKey)
        }
    }

    private func loadPreferences() -> AppPreferences {
        guard let data = userDefaults.data(forKey: preferencesKey),
              let decoded = try? JSONDecoder().decode(AppPreferences.self, from: data) else {
            return AppPreferences()
        }
        return decoded
    }

    private func saveNotificationSettings() {
        if let encoded = try? JSONEncoder().encode(notificationSettings) {
            userDefaults.set(encoded, forKey: notificationKey)
        }
    }

    private func loadNotificationSettings() -> NotificationSettings {
        guard let data = userDefaults.data(forKey: notificationKey),
              let decoded = try? JSONDecoder().decode(NotificationSettings.self, from: data) else {
            return NotificationSettings()
        }
        return decoded
    }
}