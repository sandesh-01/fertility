import SwiftUI

struct SettingsView: View {
    @StateObject private var settingsVM = SettingsViewModel()
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Profile
                Section("Profile") {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.green)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Fertility Tracker")
                                .font(.headline)
                            Text("Your cycle data stays private on your device")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }

                // MARK: - Notifications
                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $settingsVM.preferences.notificationsEnabled)
                        .onChange(of: settingsVM.preferences.notificationsEnabled) { _, newValue in
                            settingsVM.toggleNotifications()
                        }

                    if settingsVM.preferences.notificationsEnabled {
                        Toggle("Daily Reminder", isOn: $settingsVM.notificationSettings.dailyReminder)
                            .onChange(of: settingsVM.notificationSettings.dailyReminder) { _, newValue in
                                settingsVM.toggleDailyReminder()
                            }

                        Toggle("Fertile Window Alert", isOn: $settingsVM.notificationSettings.fertileWindowAlert)
                            .onChange(of: settingsVM.notificationSettings.fertileWindowAlert) { _, newValue in
                                settingsVM.toggleFertileWindowAlert()
                            }

                        Toggle("Period Prediction Alert", isOn: $settingsVM.notificationSettings.periodPredictionAlert)
                            .onChange(of: settingsVM.notificationSettings.periodPredictionAlert) { _, newValue in
                                settingsVM.togglePeriodPredictionAlert()
                            }

                        DatePicker("Reminder Time",
                                   selection: Binding(
                                    get: { settingsVM.preferences.reminderTime ?? Date() },
                                    set: { settingsVM.setReminderTime($0) }
                                   ),
                                   displayedComponents: .hourAndMinute)
                    }
                }

                // MARK: - Cycle Defaults
                Section("Cycle Defaults") {
                    HStack {
                        Text("Default Cycle Length")
                        Spacer()
                        Text("\(settingsVM.preferences.cycleLengthDefault) days")
                            .foregroundColor(.secondary)
                    }
                    Slider(value: Binding(
                        get: { Double(settingsVM.preferences.cycleLengthDefault) },
                        set: { settingsVM.setCycleLengthDefault(Int($0)) }
                    ), in: 21...45, step: 1)

                    HStack {
                        Text("Default Period Length")
                        Spacer()
                        Text("\(settingsVM.preferences.periodLengthDefault) days")
                            .foregroundColor(.secondary)
                    }
                    Slider(value: Binding(
                        get: { Double(settingsVM.preferences.periodLengthDefault) },
                        set: { settingsVM.setPeriodLengthDefault(Int($0)) }
                    ), in: 3...10, step: 1)
                }

                // MARK: - Appearance
                Section("Appearance") {
                    Picker("Theme", selection: $settingsVM.preferences.theme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.description).tag(theme)
                        }
                    }
                    .onChange(of: settingsVM.preferences.theme) { _, newTheme in
                        settingsVM.updateTheme(newTheme)
                    }

                    Picker("Language", selection: $settingsVM.preferences.language) {
                        Text("English").tag("en")
                        Text("Hindi").tag("hi")
                        Text("Marathi").tag("mr")
                    }
                    .onChange(of: settingsVM.preferences.language) { _, newLang in
                        settingsVM.setLanguage(newLang)
                    }
                }

                // MARK: - Privacy
                Section("Privacy") {
                    Toggle("Share Anonymous Data", isOn: $settingsVM.preferences.dataSharingConsent)
                        .onChange(of: settingsVM.preferences.dataSharingConsent) { _, newValue in
                            settingsVM.toggleDataSharing()
                        }

                    if settingsVM.preferences.dataSharingConsent {
                        Text("Anonymous cycle data helps improve predictions for all users.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                // MARK: - Data
                Section("Data") {
                    Button(action: { settingsVM.exportAllData() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export Your Data")
                        }
                        .foregroundColor(.blue)
                    }

                    Button(action: { settingsVM.showingResetAlert = true }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Reset All Data")
                        }
                        .foregroundColor(.red)
                    }
                }

                // MARK: - About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0").foregroundColor(.secondary)
                    }

                    Link("Privacy Policy", destination: URL(string: "https://sandesh-01.github.io/fertility/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://sandesh-01.github.io/fertility/terms")!)
                    Link("GitHub Repository", destination: URL(string: "https://github.com/sandesh-01/fertility")!)
                }
            }
            .navigationTitle("Settings")
            .alert("Reset All Data?", isPresented: $settingsVM.showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    settingsVM.resetAllData()
                }
            } message: {
                Text("This will delete all cycle records, preferences, and settings. This action cannot be undone.")
            }
            .sheet(isPresented: $settingsVM.showingDataExport) {
                if let exportData = settingsVM.exportData {
                    NavigationStack {
                        ScrollView {
                            Text(exportData)
                                .font(.system(size: 11, design: .monospaced))
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .navigationTitle("Exported Data")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Done") {
                                    settingsVM.showingDataExport = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    SettingsView()
}