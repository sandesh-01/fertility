import Foundation

// MARK: - Cycle Phase
enum CyclePhase: String, CaseIterable, Codable {
    case menstrual = "Menstrual"
    case follicular = "Follicular"
    case ovulation = "Ovulation"
    case luteal = "Luteal"

    var description: String {
        switch self {
        case .menstrual: return "Menstruation phase"
        case .follicular: return "Follicular phase"
        case .ovulation: return "Ovulation phase"
        case .luteal: return "Luteal phase"
        }
    }

    var color: String {
        switch self {
        case .menstrual: return "#e57373"
        case .follicular: return "#81c784"
        case .ovulation: return "#ffd54f"
        case .luteal: return "#64b5f6"
        }
    }
}

// MARK: - Menstrual Cycle Record
struct CycleRecord: Codable, Identifiable, Equatable {
    let id: UUID
    var startDate: Date
    var endDate: Date?
    var cycleLength: Int?      // Days from start to next start
    var periodLength: Int?     // Days of bleeding
    var symptoms: [Symptom]
    var notes: String?
    var createdAt: Date

    init(id: UUID = UUID(),
         startDate: Date,
         endDate: Date? = nil,
         cycleLength: Int? = nil,
         periodLength: Int? = nil,
         symptoms: [Symptom] = [],
         notes: String? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.cycleLength = cycleLength
        self.periodLength = periodLength
        self.symptoms = symptoms
        self.notes = notes
        self.createdAt = createdAt
    }
}

// MARK: - Symptom
enum Symptom: String, CaseIterable, Codable {
    case cramps = "Cramps"
    case bloating = "Bloating"
    case headache = "Headache"
    case moodSwings = "Mood Swings"
    case fatigue = "Fatigue"
    case acne = "Acne"
    case breastTenderness = "Breast Tenderness"
    case backPain = "Back Pain"
    case nausea = "Nausea"
    case none = "None"

    var icon: String {
        switch self {
        case .cramps: return "circle.dashed"
        case .bloating: return "circle.dotted"
        case .headache: return "headphones"
        case .moodSwings: return "face.smiling"
        case .fatigue: return "moon.zzz"
        case .acne: return "circle.righthalf.fill"
        case .breastTenderness: return "heart.fill"
        case .backPain: return "spine"
        case .nausea: return "face.surprise.fill"
        case .none: return "circle"
        }
    }
}

// MARK: - Fertility Window
struct FertilityWindow: Codable, Identifiable {
    let id: UUID
    var startDate: Date
    var endDate: Date
    var ovulationDate: Date
    var isFertile: Bool
    var phase: CyclePhase

    init(id: UUID = UUID(),
         startDate: Date,
         endDate: Date,
         ovulationDate: Date,
         isFertile: Bool = true,
         phase: CyclePhase = .ovulation) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.ovulationDate = ovulationDate
        self.isFertile = isFertile
        self.phase = phase
    }
}

// MARK: - Cycle Statistics
struct CycleStats: Codable, Equatable {
    var averageCycleLength: Double
    var averagePeriodLength: Double
    var lastPeriodStart: Date?
    var nextPeriodPrediction: Date?
    var totalCyclesTracked: Int

    init(averageCycleLength: Double = 28.0,
         averagePeriodLength: Double = 5.0,
         lastPeriodStart: Date? = nil,
         nextPeriodPrediction: Date? = nil,
         totalCyclesTracked: Int = 0) {
        self.averageCycleLength = averageCycleLength
        self.averagePeriodLength = averagePeriodLength
        self.lastPeriodStart = lastPeriodStart
        self.nextPeriodPrediction = nextPeriodPrediction
        self.totalCyclesTracked = totalCyclesTracked
    }
}