# Fertility

A SwiftUI fertility tracking app for iOS.

## Features

- **Cycle tracking** — Record period start/end dates and symptoms
- **Fertility window prediction** — Calculates ovulation and fertile days based on cycle history
- **Cycle phase detection** — Shows current phase: Menstrual, Follicular, Ovulation, or Luteal
- **Cycle statistics** — Average cycle length, period length, and next period prediction
- **Symptom tracking** — Track cramps, bloating, mood swings, fatigue, and more
- **Settings & Preferences** — Theme, language, notifications, cycle defaults, privacy, data export
- **Local storage** — All data saved privately on device via UserDefaults

## Requirements

- iOS 17+
- Swift 5.9+
- Xcode 15+

## Setup

```bash
git clone https://github.com/sandesh-01/fertility.git
cd fertility
swift build
```

## Project Structure

```
fertility/
├── Package.swift              # SwiftPM manifest
├── Info.plist                 # App configuration
├── README.md
├── .gitignore
└── Sources/
    ├── App/
    │   └── FertilityApp.swift # App entry point
    ├── Models/
    │   └── CycleModels.swift  # CycleRecord, FertilityWindow, CycleStats, Symptom, CyclePhase
    ├── ViewModels/
    │   └── CycleViewModel.swift # Cycle logic, phase detection, fertility calculation
    └── UI/
        └── DashboardView.swift # Main UI with phase card, stats, fertility window, records list
```

## Contributing

This is an open source project. Contributions are welcome!

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

MIT License