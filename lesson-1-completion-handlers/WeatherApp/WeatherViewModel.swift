import Foundation

/// Tutorial: Step 4 — The ViewModel
/// Connects the WeatherService to the UI using ObservableObject

class WeatherViewModel: ObservableObject {

    // MARK: - DOCS: Published Props
    /// @Published: Changes automatically trigger UI updates
    /// Any view using @StateObject or @ObservedObject will re-render
    @Published var temperature: Double?
    @Published var condition: WeatherCondition?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = WeatherService()

    // MARK: - DOCS: Fetch Method
    func fetchWeather() {
        // San Francisco coordinates (hardcoded for simplicity)
        let latitude = 37.7749
        let longitude = -122.4194

        isLoading = true
        errorMessage = nil

        // MARK: - DOCS: Weak Self
        // [weak self] prevents retain cycles — the closure might outlive this object
        service.fetchWeather(latitude: latitude, longitude: longitude) { [weak self] result in

            // MARK: - DOCS: Main Thread
            // CRITICAL: UI updates MUST happen on the main thread
            // The completion handler runs on a background thread by default
            // Without this, the app may crash or behave unpredictably
            DispatchQueue.main.async {
                self?.isLoading = false

                switch result {
                case .success(let response):
                    self?.temperature = response.current.temperature2m
                    self?.condition = WeatherCondition(code: response.current.weatherCode)

                case .failure(let error):
                    self?.errorMessage = self?.errorDescription(for: error)
                }
            }
        }
    }

    private func errorDescription(for error: WeatherService.WeatherError) -> String {
        switch error {
        case .invalidURL:
            return "Invalid URL"
        case .networkError:
            return "Network error. Check your connection."
        case .invalidResponse:
            return "Invalid server response"
        case .decodingError:
            return "Could not parse weather data"
        }
    }
}
