import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension URLSession {
    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        return try await withCheckedThrowingContinuation { continuation in
            let task = self.dataTask(with: request) { data, response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let data = data, let response = response {
                    continuation.resume(returning: (data, response))
                } else {
                    continuation.resume(throwing: URLError(.unknown))
                }
            }
            task.resume()
        }
    }
}

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}


public class Rumble {

    private let apiMain = "https://rumble.com/-api"
    private let api = "https://rumble.com/service.php"
    private let apiPodscribe = "https://ipv4.pdscrb.com/"
    private let apiKetch = "https://global.ketchcdn.com/web/v3"

    private let headers: [String: String]

    public init() {
        self.headers = [
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,image/jxl,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7",
            "sec-fetch-user": "?1",
            "Connection": "keep-alive",
            "Accept-Language": "en-US,en;q=0.9",
            "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36"
        ]
    }


    private func fetchJSON(from urlString: String,method: HTTPMethod = .get,body: Data? = nil,queryParameters: [String: String]? = nil) async throws -> Any {
        var urlComponents = URLComponents(string: urlString)
        if let queryParameters = queryParameters {
            urlComponents?.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = urlComponents?.url else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.allHTTPHeaderFields = headers
        if let body = body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONSerialization.jsonObject(with: data)
    }

    public func getMainPage() async throws -> Any {
        try await fetchJSON(
            from: "\(apiMain)/homepage/layout",
            queryParameters: ["stack": "three_or_four"]
        )
    }

    public func getChannelVideosList(
        name: String = "shorts.feed",
        offset: Int = 0,
        limit: Int = 7,
        apiType: Int = 7,
        options: String = "video.full,video.vertical_thumb,video.dthumbs",
        tzo: String = "-300",
        tzi: String = "America/New_York",
        creatorId: String
    ) async throws -> Any {
        try await fetchJSON(
            from: api,
            queryParameters: [
                "name": name,
                "offset": String(offset),
                "limit": String(limit),
                "api": String(apiType),
                "creator_id": creatorId,
                "options": options,
                "tzo": tzo,
                "tzi": tzi
            ]
        )
    }

    public func getVideoInfo(
        name: String = "video.autoplay",
        apiType: Int = 7,
        options: String = "video.full",
        tzo: String = "-300",
        tzi: String = "America/New_York",
        videoId: Int
    ) async throws -> Any {
        try await fetchJSON(
            from: api,
            queryParameters: [
                "name": name,
                "api": String(apiType),
                "video_id": String(videoId),
                "options": options,
                "tzo": tzo,
                "tzi": tzi
            ]
        )
    }

    public func getMyIp() async throws -> Any {
        try await fetchJSON(from: apiPodscribe)
    }

    public func getKetchIp() async throws -> Any {
        try await fetchJSON(from: "\(apiKetch)/ip")
    }
}
