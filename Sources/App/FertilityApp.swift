import SwiftUI

@main
struct FertilityApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.green)
                
                Text("Fertility Tracker")
                    .font(.system(size: 28, weight: .bold))
                
                Text("Track your cycle and fertility window")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                
                NavigationLink("Get Started") {
                    DashboardView()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Fertility")
        }
    }
}

struct DashboardView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Dashboard")
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("Your fertility data will appear here.")
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Dashboard")
    }
}