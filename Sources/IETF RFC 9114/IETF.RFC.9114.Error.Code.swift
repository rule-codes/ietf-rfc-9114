public import IETF_RFC

extension IETF.RFC.`9114`.Error {

    @frozen public struct Code: RawRepresentable, Hashable, Sendable {

        public let rawValue: UInt64

        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9114`.Error.Code: CaseIterable {

    public static var none: Self { Self(rawValue: 0x0100) }

    public static var `protocol`: Self { Self(rawValue: 0x0101) }

    public static var `internal`: Self { Self(rawValue: 0x0102) }

    public static var streamCreation: Self { Self(rawValue: 0x0103) }

    public static var closedCriticalStream: Self { Self(rawValue: 0x0104) }

    public static var frameUnexpected: Self { Self(rawValue: 0x0105) }

    public static var frame: Self { Self(rawValue: 0x0106) }

    public static var excessiveLoad: Self { Self(rawValue: 0x0107) }

    public static var id: Self { Self(rawValue: 0x0108) }

    public static var settings: Self { Self(rawValue: 0x0109) }

    public static var missingSettings: Self { Self(rawValue: 0x010A) }

    public static var requestRejected: Self { Self(rawValue: 0x010B) }

    public static var requestCancelled: Self { Self(rawValue: 0x010C) }

    public static var requestIncomplete: Self { Self(rawValue: 0x010D) }

    public static var message: Self { Self(rawValue: 0x010E) }

    public static var connect: Self { Self(rawValue: 0x010F) }

    public static var versionFallback: Self { Self(rawValue: 0x0110) }

    public static var allCases: [Self] {
        [
            .none, .protocol, .internal, .streamCreation, .closedCriticalStream, .frameUnexpected,
            .frame, .excessiveLoad, .id, .settings, .missingSettings, .requestRejected,
            .requestCancelled, .requestIncomplete, .message, .connect, .versionFallback,
        ]
    }
}

extension IETF.RFC.`9114`.Error.Code {

    public var isDefined: Bool {
        name != nil
    }

    public var isReserved: Bool {
        rawValue >= 0x21 && (rawValue - 0x21).isMultiple(of: 0x1F)
    }

    public var meaning: Self {
        isDefined ? self : .none
    }

    public var name: String? {
        switch self {
        case .none: "H3_NO_ERROR"
        case .protocol: "H3_GENERAL_PROTOCOL_ERROR"
        case .internal: "H3_INTERNAL_ERROR"
        case .streamCreation: "H3_STREAM_CREATION_ERROR"
        case .closedCriticalStream: "H3_CLOSED_CRITICAL_STREAM"
        case .frameUnexpected: "H3_FRAME_UNEXPECTED"
        case .frame: "H3_FRAME_ERROR"
        case .excessiveLoad: "H3_EXCESSIVE_LOAD"
        case .id: "H3_ID_ERROR"
        case .settings: "H3_SETTINGS_ERROR"
        case .missingSettings: "H3_MISSING_SETTINGS"
        case .requestRejected: "H3_REQUEST_REJECTED"
        case .requestCancelled: "H3_REQUEST_CANCELLED"
        case .requestIncomplete: "H3_REQUEST_INCOMPLETE"
        case .message: "H3_MESSAGE_ERROR"
        case .connect: "H3_CONNECT_ERROR"
        case .versionFallback: "H3_VERSION_FALLBACK"
        default: nil
        }
    }
}

extension IETF.RFC.`9114`.Error.Code: CustomStringConvertible {

    public var description: String {
        name ?? "0x" + String(rawValue, radix: 16)
    }
}
