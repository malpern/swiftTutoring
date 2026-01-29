import Foundation

// MARK: - DOCS: Response Model
/// These structs match the JSON structure returned by Open-Meteo API
/// Tutorial: Step 2 — Data Models

struct WeatherResponse: Codable {
    let current: CurrentWeather
}

struct CurrentWeather: Codable {
    let temperature2m: Double
    let weatherCode: Int

    // MARK: - DOCS: CodingKeys
    /// Maps JSON keys (snake_case) to Swift properties (camelCase)
    /// The API returns "temperature_2m" but we want "temperature2m"
    enum CodingKeys: String, CodingKey {
        case temperature2m = "temperature_2m"
        case weatherCode = "weather_code"
    }
}

// MARK: - DOCS: Condition Mapping
/// Converts WMO weather codes to app-friendly conditions
/// Reference: https://open-meteo.com/en/docs

enum WeatherCondition {
    case clear
    case cloudy
    case rainy
    case snowy
    case unknown

    init(code: Int) {
        switch code {
        case 0, 1:
            self = .clear
        case 2, 3:
            self = .cloudy
        case 51...67, 80...82:
            self = .rainy
        case 71...77, 85, 86:
            self = .snowy
        default:
            self = .unknown
        }
    }

    var description: String {
        switch self {
        case .clear: return "Clear"
        case .cloudy: return "Cloudy"
        case .rainy: return "Rainy"
        case .snowy: return "Snowy"
        case .unknown: return "Unknown"
        }
    }

    var iconName: String {
        switch self {
        case .clear: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .snowy: return "cloud.snow.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}
