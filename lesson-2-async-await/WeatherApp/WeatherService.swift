import Foundation

/// Tutorial: Step 1 — The Service Transformation
/// Compare this to Lesson 1's completion handler version

class WeatherService {

    // MARK: - DOCS: Error Types
    /// Simpler than Lesson 1 — no need for networkError case
    /// URLSession.data(from:) throws its own errors
    enum WeatherError: Error {
        case invalidURL
        case invalidResponse
        case decodingError(Error)
    }

    // MARK: - DOCS: Async Signature
    /// async: Function can suspend (pause) without blocking
    /// throws: Errors propagate up naturally with try/catch
    /// Returns the data directly — no completion callback!
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {

        // MARK: - DOCS: Build URL
        // Same as Lesson 1
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,weather_code"

        guard let url = URL(string: urlString) else {
            // MARK: - DOCS: Throw Error
            // throw replaces completion(.failure(...))
            throw WeatherError.invalidURL
        }

        // MARK: - DOCS: Await Data
        // This line SUSPENDS until the network responds
        // The thread is freed to do other work while waiting
        // Replaces: URLSession.shared.dataTask(with:) { ... }
        let (data, response) = try await URLSession.shared.data(from: url)

        // MARK: - DOCS: Validate Response
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw WeatherError.invalidResponse
        }

        // MARK: - DOCS: Decode JSON
        // Return directly — the caller receives this value
        return try JSONDecoder().decode(WeatherResponse.self, from: data)
    }
}
