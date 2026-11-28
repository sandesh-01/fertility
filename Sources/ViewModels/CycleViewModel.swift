import Foundation
import SwiftUI

// MARK: - Cycle ViewModel
@MainActor
class CycleViewModel: ObservableObject {
    @Published var cycleRecords: [CycleRecord] = []
    @Published var fertilityWindow: FertilityWindow?
    @Published var cycleStats: CycleStats = CycleStats()
    @Published var currentPhase: CyclePhase = .follicular

    private let calendar = Calendar.current

    init() {
        loadCycleRecords()
        updateCurrentPhase()
        updateFertilityWindow()
        updateCycleStats()
    }

    // MARK: - Record Management

    func addCycleRecord(startDate: Date, endDate: Date? = nil, symptoms: [Symptom] = [], notes: String? = nil) {
        let record = CycleRecord(
            startDate: startDate,
            endDate: endDate,
            symptoms: symptoms,
            notes: notes
        )

        // Calculate cycle length from previous record
        if let previous = cycleRecords.last {
            let daysBetween = calendar.dateComponents([.day], from: previous.startDate, to: startDate).day ?? 0
            var updatedRecord = record
            updatedRecord.cycleLength = daysBetween
            cycleRecords.append(updatedRecord)
        } else {
            cycleRecords.append(record)
        }

        saveCycleRecords()
        updateCurrentPhase()
        updateFertilityWindow()
        updateCycleStats()
    }

    func endCurrentPeriod(at date: Date) {
        guard var last = cycleRecords.last, last.endDate == nil else { return }
        last.endDate = date
        let periodDays = calendar.dateComponents([.day], from: last.startDate, to: date).day ?? 0
        last.periodLength = periodDays

        if let index = cycleRecords.firstIndex(where: { $0.id == last.id }) {
            cycleRecords[index] = last
        }

        saveCycleRecords()
        updateCycleStats()
    }

    func deleteRecord(_ record: CycleRecord) {
        cycleRecords.removeAll { $0.id == record.id }
        saveCycleRecords()
        updateCurrentPhase()
        updateFertilityWindow()
        updateCycleStats()
    }

    // MARK: - Calculations

    private func updateCurrentPhase() {
        guard let lastStart = cycleRecords.last?.startDate else {
            currentPhase = .follicular
            return
        }

        let daysSinceLastPeriod = calendar.dateComponents([.day], from: lastStart, to: Date()).day ?? 0
        let cycleLength = cycleStats.averageCycleLength > 0 ? cycleStats.averageCycleLength : 28.0

        if daysSinceLastPeriod <= 5 {
            currentPhase = .menstrual
        } else if daysSinceLastPeriod < cycleLength - 14 {
            currentPhase = .follicular
        } else if daysSinceLastPeriod >= cycleLength - 14 && daysSinceLastPeriod <= cycleLength - 10 {
            currentPhase = .ovulation
        } else {
            currentPhase = .luteal
        }
    }

    private func updateFertilityWindow() {
        guard let lastStart = cycleRecords.last?.startDate else { return }

        let cycleLength = Int(cycleStats.averageCycleLength > 0 ? cycleStats.averageCycleLength : 28.0)
        let ovulationDay = cycleLength - 14

        guard let ovulationDate = calendar.date(byAdding: .day, value: ovulationDay, to: lastStart) else { return }

        // Fertile window: 5 days before ovulation to 1 day after
        guard let windowStart = calendar.date(byAdding: .day, value: -5, to: ovulationDate),
              let windowEnd = calendar.date(byAdding: .day, value: 1, to: ovulationDate) else { return }

        fertilityWindow = FertilityWindow(
            startDate: windowStart,
            endDate: windowEnd,
            ovulationDate: ovulationDate,
            isFertile: calendar.isDateInToday(Date()) || (Date() >= windowStart && Date() <= windowEnd),
            phase: currentPhase
        )
    }

    private func updateCycleStats() {
        guard cycleRecords.count > 0 else {
            cycleStats = CycleStats()
            return
        }

        let validCycles = cycleRecords.compactMap { $0.cycleLength }
        let validPeriods = cycleRecords.compactMap { $0.periodLength }

        let avgCycle = validCycles.isEmpty ? 28.0 : Double(validCycles.reduce(0, +)) / Double(validCycles.count)
        let avgPeriod = validPeriods.isEmpty ? 5.0 : Double(validPeriods.reduce(0, +)) / Double(validPeriods.count)

        let lastPeriodStart = cycleRecords.last?.startDate
        let nextPrediction: Date?
        if let lastStart = lastPeriodStart, avgCycle > 0 {
            nextPrediction = calendar.date(byAdding: .day, value: Int(avgCycle), to: lastStart)
        } else {
            nextPrediction = nil
        }

        cycleStats = CycleStats(
            averageCycleLength: avgCycle,
            averagePeriodLength: avgPeriod,
            lastPeriodStart: lastPeriodStart,
            nextPeriodPrediction: nextPrediction,
            totalCyclesTracked: cycleRecords.count
        )
    }

    // MARK: - Persistence

    private func saveCycleRecords() {
        if let encoded = try? JSONEncoder().encode(cycleRecords) {
            UserDefaults.standard.set(encoded, forKey: "cycleRecords")
        }
    }

    private func loadCycleRecords() {
        guard let data = UserDefaults.standard.data(forKey: "cycleRecords"),
              let decoded = try? JSONDecoder().decode([CycleRecord].self, from: data) else {
            return
        }
        cycleRecords = decoded
    }
}