import Foundation

/// Tutorial: Step 2 — @MainActor
/// Compare this to Lesson 1's DispatchQueue.main.async version

// MARK: - DOCS: MainActor
/// @MainActor: Guarantees ALL code in this class runs on the main thread
/// The compiler enforces this — no more runtime crashes from background UI updates
/// Replaces: DispatchQueue.main.async { ... } everywhere
@MainActor
class WeatherViewModel: ObservableObject {

    // MARK: - DOCS: Published Props
    /// Same as Lesson 1 — @Published triggers UI updates
    @Published var temperature: Double?
    @Published var condition: WeatherCondition?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = WeatherService()

    // MARK: - DOCS: Fetch Method
    func fetchWeather() {
        let latitude = 37.7749
        let longitude = -122.4194

        isLoading = true
        errorMessage = nil

        // MARK: - DOCS: Task Bridge
        /// Task { } creates an async context from synchronous code
        /// This is needed because fetchWeather() is called from SwiftUI (sync)
        /// but our service method is async
        Task {
            // MARK: - DOCS: Try Await
            /// do/try/catch replaces Result + switch
            /// Errors propagate naturally — no nested callbacks
            do {
                let response = try await service.fetchWeather(latitude: latitude, longitude: longitude)

                // MARK: - DOCS: Auto Main Thread
                /// No DispatchQueue.main.async needed!
                /// @MainActor guarantees we're already on the main thread
                /// This is the BIG win of modern concurrency
                self.temperature = response.current.temperature2m
                self.condition = WeatherCondition(code: response.current.weatherCode)

            } catch {
                self.errorMessage = "Failed to load weather"
            }

            self.isLoading = false
        }
    }
}
