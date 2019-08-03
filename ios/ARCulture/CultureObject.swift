import Foundation

struct CultureObject: Codable {
    let id: Int
    let title: String
    let description: String
    let lat: Double
    let lon: Double
    let yearLost: Int?
    let modelUrl: String?
    let likes: Int?
}
