import SwiftUI

/// Tutorial: Step 3 — Task and .task
/// Compare this to Lesson 1's .onAppear version

struct ContentView: View {

    // MARK: - DOCS: StateObject
    /// Same as Lesson 1 — creates and owns the ViewModel
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue, .cyan, .mint],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("San Francisco")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)

                weatherCard
                    .padding(.horizontal, 40)

                Button {
                    viewModel.fetchWeather()
                } label: {
                    Text("Refresh")
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(.white)
                        .clipShape(Capsule())
                }
            }
        }
        // MARK: - DOCS: Task Modifier
        /// .task replaces .onAppear for async work
        /// KEY BENEFIT: Automatically CANCELS when the view disappears
        /// This prevents wasted network calls and potential crashes
        /// Compare to Lesson 1's .onAppear which does NOT auto-cancel
        .task {
            viewModel.fetchWeather()
        }
    }

    // MARK: - DOCS: Weather Card
    @ViewBuilder
    private var weatherCard: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(height: 100)
            } else if let error = viewModel.errorMessage {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundStyle(.red)
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else if let temp = viewModel.temperature,
                      let condition = viewModel.condition {
                Image(systemName: condition.iconName)
                    .font(.system(size: 60))
                    .foregroundStyle(iconColor(for: condition))

                Text("\(Int(temp))°C")
                    .font(.system(size: 50, weight: .thin))

                Text(condition.description)
                    .font(.title3)
                    .foregroundStyle(.secondary)
            } else {
                Text("No data")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func iconColor(for condition: WeatherCondition) -> Color {
        switch condition {
        case .clear: return .yellow
        case .cloudy: return .gray
        case .rainy: return .blue
        case .snowy: return .cyan
        case .unknown: return .secondary
        }
    }
}

#Preview {
    ContentView()
}
