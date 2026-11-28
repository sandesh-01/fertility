import SwiftUI

struct DashboardView: View {
    @StateObject private var cycleVM = CycleViewModel()
    @State private var showingAddRecord = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Current Phase Card
                    PhaseCard(phase: cycleVM.currentPhase)

                    // Cycle Stats
                    StatsCard(stats: cycleVM.cycleStats)

                    // Fertility Window
                    if let window = cycleVM.fertilityWindow {
                        FertilityWindowCard(window: window)
                    }

                    // Recent Records
                    RecordsList(records: cycleVM.cycleRecords, onDelete: { cycleVM.deleteRecord($0) })
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddRecord = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddRecord) {
                AddCycleRecordView(cycleVM: cycleVM)
            }
        }
    }
}

// MARK: - Phase Card
struct PhaseCard: View {
    let phase: CyclePhase

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(Color(hex: phase.color))
                Text("Current Cycle Phase")
                    .font(.headline)
                Spacer()
            }

            Text(phase.rawValue)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color(hex: phase.color))

            Text(phase.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(hex: phase.color).opacity(0.1))
        .cornerRadius(16)
    }
}

// MARK: - Stats Card
struct StatsCard: View {
    let stats: CycleStats

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cycle Statistics")
                .font(.headline)

            HStack(spacing: 16) {
                StatItem(title: "Avg Cycle Length", value: "\(Int(stats.averageCycleLength)) days")
                StatItem(title: "Avg Period Length", value: "\(Int(stats.averagePeriodLength)) days")
                StatItem(title: "Cycles Tracked", value: "\(stats.totalCyclesTracked)")
            }

            if let next = stats.nextPeriodPrediction {
                HStack {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundColor(.secondary)
                    Text("Next period predicted: \(next.formatted(date: .abbreviated, time: .omitted))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 17, weight: .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Fertility Window Card
struct FertilityWindowCard: View {
    let window: FertilityWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("Fertility Window")
                    .font(.headline)
                Spacer()
            }

            Text("\(window.startDate.formatted(date: .abbreviated, time: .omitted)) — \(window.endDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.system(size: 20, weight: .semibold))

            Text("Ovulation: \(window.ovulationDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(window.isFertile ? "You are in your fertile window today." : "Not in fertile window today.")
                .font(.caption)
                .foregroundColor(window.isFertile ? .red : .green)
                .padding(.top, 4)
        }
        .padding()
        .background(Color(red: 1.0, green: 0.95, blue: 0.95))
        .cornerRadius(16)
    }
}

// MARK: - Records List
struct RecordsList: View {
    let records: [CycleRecord]
    let onDelete: (CycleRecord) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Cycles")
                    .font(.headline)
                Spacer()
                Text("\(records.count)")
                    .font(.caption)
                    .padding(6)
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(8)
            }

            if records.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("No cycles tracked yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Tap + to add your first cycle record")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ForEach(records.reversed()) { record in
                    CycleRecordRow(record: record, onDelete: { onDelete(record) })
                }
            }
        }
    }
}

// MARK: - Cycle Record Row
struct CycleRecordRow: View {
    let record: CycleRecord
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline)
                    .fontWeight(.medium)
                if let length = record.cycleLength {
                    Text("\(length) day cycle")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if !record.symptoms.isEmpty {
                FlowLayout {
                    ForEach(record.symptoms, id: \.self) { symptom in
                        Text(symptom.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(6)
                    }
                }
            }

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Add Cycle Record View
struct AddCycleRecordView: View {
    @ObservedObject var cycleVM: CycleViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var startDate = Date()
    @State private var endDate: Date? = nil
    @State private var selectedSymptoms: [Symptom] = []
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Period Start Date") {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                }

                Section("Period End Date") {
                    DatePicker("End Date", selection: Binding(
                        get: { endDate ?? Calendar.current.date(byAdding: .day, value: 5, to: startDate) ?? Date() },
                        set: { endDate = $0 }
                    ), displayedComponents: .date)
                }

                Section("Symptoms") {
                    ForEach(Symptom.allCases.filter { $0 != .none }, id: \.self) { symptom in
                        Button(action: {
                            if selectedSymptoms.contains(symptom) {
                                selectedSymptoms.removeAll { $0 == symptom }
                            } else {
                                selectedSymptoms.append(symptom)
                            }
                        }) {
                            HStack {
                                Image(systemName: symptom.icon)
                                Text(symptom.rawValue)
                                Spacer()
                                if selectedSymptoms.contains(symptom) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }

                Section("Notes") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }

            Section {
                Button(action: saveRecord) {
                    Text("Save Record")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .navigationTitle("New Cycle Record")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Cancel") { dismiss() }
            }
        }
    }

    private func saveRecord() {
        cycleVM.addCycleRecord(
            startDate: startDate,
            endDate: endDate,
            symptoms: selectedSymptoms,
            notes: notes.isEmpty ? nil : notes
        )
        dismiss()
    }
}

// MARK: - Flow Layout (for symptom tags)
struct FlowLayout: View {
    let items: [AnyView]

    init<Content: View>(@ViewBuilder content: () -> Content) {
        self.items = content().map { AnyView($0) }
    }

    var body: some View {
        GeometryReader { geometry in
            self.generateContent(in: geometry.size)
        }
    }

    private func generateContent(in size: CGSize) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero

        return ZStack(alignment: .topLeading) {
            ForEach(self.items, id: \.self) { item in
                item
                    .alignmentGuide(.leading, computeValue: { d in
                        if abs(width - d.width) > size.width {
                            width = 0
                            height -= d.height
                        }
                        let result = width
                        if item == self.items.last! {
                            width = 0 // last item
                        } else {
                            width -= d.width
                        }
                        return result
                    })
                    .alignmentGuide(.top, computeValue: { _ in height })
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard hex.count == 6 else { return nil }
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}