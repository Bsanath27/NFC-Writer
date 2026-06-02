import Foundation

enum NFCInputValidationError: Error {
    case emptyText
    case textTooLong(maxBytes: Int)
    case emptyTitle
    case titleTooLong(maxCharacters: Int)
    case emptyURL
    case invalidURL
    case urlTooLong(maxBytes: Int)

    var message: String {
        switch self {
        case .emptyText:
            return String(localized: "validation.text.empty")
        case .textTooLong(let maxBytes):
            return String(format: String(localized: "validation.text.tooLong"), maxBytes)
        case .emptyTitle:
            return String(localized: "validation.title.empty")
        case .titleTooLong(let maxCharacters):
            return String(format: String(localized: "validation.title.tooLong"), maxCharacters)
        case .emptyURL:
            return String(localized: "validation.url.empty")
        case .invalidURL:
            return String(localized: "validation.url.invalid")
        case .urlTooLong(let maxBytes):
            return String(format: String(localized: "validation.url.tooLong"), maxBytes)
        }
    }
}

enum NFCInputValidator {
    struct ValidatedLinkInput {
        let title: String
        let normalizedURL: String
    }

    static let maxTextPayloadBytes = 512
    static let maxURLPayloadBytes = 1024
    static let maxTitleCharacters = 80

    private static let supportedSchemes: Set<String> = [
        "http", "https", "mailto", "tel", "ftp", "file", "wifi"
    ]

    static func validateText(_ value: String) -> Result<String, NFCInputValidationError> {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            return .failure(.emptyText)
        }

        guard trimmed.lengthOfBytes(using: .utf8) <= maxTextPayloadBytes else {
            return .failure(.textTooLong(maxBytes: maxTextPayloadBytes))
        }

        return .success(trimmed)
    }

    static func validateLink(title: String, url: String) -> Result<ValidatedLinkInput, NFCInputValidationError> {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty else {
            return .failure(.emptyTitle)
        }

        guard trimmedTitle.count <= maxTitleCharacters else {
            return .failure(.titleTooLong(maxCharacters: maxTitleCharacters))
        }

        switch validateURL(url) {
        case .success(let normalizedURL):
            return .success(ValidatedLinkInput(title: trimmedTitle, normalizedURL: normalizedURL))
        case .failure(let error):
            return .failure(error)
        }
    }

    static func validateURL(_ rawURL: String) -> Result<String, NFCInputValidationError> {
        let normalized = normalizeURL(rawURL)

        guard !normalized.isEmpty else {
            return .failure(.emptyURL)
        }

        guard normalized.lengthOfBytes(using: .utf8) <= maxURLPayloadBytes else {
            return .failure(.urlTooLong(maxBytes: maxURLPayloadBytes))
        }

        guard let components = URLComponents(string: normalized),
              let scheme = components.scheme?.lowercased(),
              supportedSchemes.contains(scheme),
              hasValidPayload(in: components, scheme: scheme) else {
            return .failure(.invalidURL)
        }

        return .success(normalized)
    }

    static func normalizeURL(_ rawURL: String) -> String {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return ""
        }

        if let components = URLComponents(string: trimmed),
           let scheme = components.scheme,
           !scheme.isEmpty {
            return trimmed
        }

        return "https://" + trimmed
    }

    private static func hasValidPayload(in components: URLComponents, scheme: String) -> Bool {
        switch scheme {
        case "http", "https", "ftp":
            return !(components.host?.isEmpty ?? true)
        case "file":
            return !components.path.isEmpty
        case "mailto", "tel", "wifi":
            return !components.path.isEmpty || !(components.host?.isEmpty ?? true) || components.query != nil
        default:
            return false
        }
    }
}
