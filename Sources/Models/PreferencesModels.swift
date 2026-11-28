import Foundation

// MARK: - User Preferences
struct AppPreferences: Codable, Equatable {
    var notificationsEnabled: Bool
    var reminderTime: Date?
    var cycleLengthDefault: Int
    var periodLengthDefault: Int
    var theme: AppTheme
    var language: String
    var dataSharingConsent: Bool
    var lastUpdated: Date

    init(notificationsEnabled: Bool = true,
         reminderTime: Date? = nil,
         cycleLengthDefault: Int = 28,
         periodLengthDefault: Int = 5,
         theme: AppTheme = .system,
         language: String = "en",
         dataSharingConsent: Bool = false,
         lastUpdated: Date = Date()) {
        self.notificationsEnabled = notificationsEnabled
        self.reminderTime = reminderTime
        self.cycleLengthDefault = cycleLengthDefault
        self.periodLengthDefault = periodLengthDefault
        self.theme = theme
        self.language = language
        self.dataSharingConsent = dataSharingConsent
        self.lastUpdated = lastUpdated
    }
}

// MARK: - App Theme
enum AppTheme: String, CaseIterable, Codable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var description: String { rawValue }
}

// MARK: - Notification Settings
struct NotificationSettings: Codable, Equatable {
    var dailyReminder: Bool
    var fertileWindowAlert: Bool
    var periodPredictionAlert: Bool
    var reminderTime: Date

    init(dailyReminder: Bool = true,
         fertileWindowAlert: Bool = true,
         periodPredictionAlert: Bool = true,
         reminderTime: Date = Date()) {
        self.dailyReminder = dailyReminder
        self.fertileWindowAlert = fertileWindowAlert
        self.periodPredictionAlert = periodPredictionAlert
        self.reminderTime = reminderTime
    }
}