import Foundation

/// Tutorial: Step 3 — The Service Layer
/// This class handles all API communication using completion handlers

class WeatherService {

    // MARK: - DOCS: Error Types
    /// Custom errors for different failure scenarios
    /// Using an enum makes error handling type-safe
    enum WeatherError: Error {
        case invalidURL
        case networkError(Error)
        case invalidResponse
        case decodingError(Error)
    }

    // MARK: - DOCS: Completion Handler
    /// @escaping: The closure is called LATER, after the function returns
    /// Result<Success, Failure>: Either .success(data) or .failure(error)
    func fetchWeather(
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<WeatherResponse, WeatherError>) -> Void
    ) {
        // MARK: - DOCS: Build URL
        // Construct the API endpoint with query parameters
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,weather_code"

        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return
        }

        // MARK: - DOCS: Data Task
        // Create the network request — closure runs on BACKGROUND thread
        let task = URLSession.shared.dataTask(with: url) { data, response, error in

            // MARK: - DOCS: Handle Errors
            // Check for network-level errors (no connection, timeout, etc.)
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }

            // MARK: - DOCS: Validate Response
            // Ensure we got HTTP 200 and have data
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200,
                  let data = data else {
                completion(.failure(.invalidResponse))
                return
            }

            // MARK: - DOCS: Decode JSON
            // Convert JSON bytes into our Swift model using Codable
            do {
                let decoder = JSONDecoder()
                let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
                completion(.success(weatherResponse))
            } catch {
                completion(.failure(.decodingError(error)))
            }
        }

        // MARK: - DOCS: Start Request
        // Actually send the request — forgetting this is a common bug!
        task.resume()
    }
}
