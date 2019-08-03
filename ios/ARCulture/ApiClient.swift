import Foundation

enum ApiError: Error {
    case badUrl
    case noData
    case noModel
}

final class ApiClient {
    static let shared = ApiClient()

    private let session = URLSession.shared
    private let decoder = JSONDecoder()

    private func request<T: Decodable>(_ path: String, method: String = "GET", completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = URL(string: Config.baseURL + path) else {
            completion(.failure(ApiError.badUrl))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        session.dataTask(with: request) { [decoder] data, _, error in
            let result: Result<T, Error>
            if let error = error {
                result = .failure(error)
            } else if let data = data {
                do {
                    result = .success(try decoder.decode(T.self, from: data))
                } catch {
                    result = .failure(error)
                }
            } else {
                result = .failure(ApiError.noData)
            }
            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }

    func objects(completion: @escaping (Result<[CultureObject], Error>) -> Void) {
        request("/api/objects", completion: completion)
    }

    func like(_ id: Int, completion: @escaping (Result<CultureObject, Error>) -> Void) {
        request("/api/objects/\(id)/like", method: "POST", completion: completion)
    }

    func downloadModel(of object: CultureObject, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let path = object.modelUrl, let url = URL(string: Config.baseURL + path) else {
            completion(.failure(ApiError.noModel))
            return
        }
        session.downloadTask(with: url) { location, _, error in
            let result: Result<URL, Error>
            if let error = error {
                result = .failure(error)
            } else if let location = location {
                let target = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("model-\(object.id).obj")
                try? FileManager.default.removeItem(at: target)
                do {
                    try FileManager.default.moveItem(at: location, to: target)
                    result = .success(target)
                } catch {
                    result = .failure(error)
                }
            } else {
                result = .failure(ApiError.noData)
            }
            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }
}
