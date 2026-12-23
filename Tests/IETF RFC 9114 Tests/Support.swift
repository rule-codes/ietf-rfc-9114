import IETF_RFC_9110
import IETF_RFC_9113
import IETF_RFC_9114

typealias HTTP = IETF.RFC.`9110`
typealias HTTP2 = IETF.RFC.`9113`
typealias HTTP3 = IETF.RFC.`9114`

extension HTTP3.Field.Section {
    init(_ fields: [(String, String)]) {
        self.init(fields.map { HTTP2.Field(name: $0.0, value: $0.1) })
    }
}

enum Version: CaseIterable {
    case http2
    case http3

    func request(_ fields: [(String, String)]) -> HTTP2.Error? {
        let lines = fields.map { HTTP2.Field(name: $0.0, value: $0.1) }
        switch self {
        case .http2:
            do throws(HTTP2.Error) {
                _ = try HTTP2.Request(HTTP2.Field.Section(lines))
                return nil
            } catch {
                return error
            }

        case .http3:
            do throws(HTTP3.Error) {
                _ = try HTTP2.Request(HTTP3.Field.Section(lines))
                return nil
            } catch {
                return error.fault
            }
        }
    }

    func response(_ fields: [(String, String)]) -> HTTP2.Error? {
        let lines = fields.map { HTTP2.Field(name: $0.0, value: $0.1) }
        switch self {
        case .http2:
            do throws(HTTP2.Error) {
                _ = try HTTP.Message.Response<Never>(HTTP2.Field.Section(lines))
                return nil
            } catch {
                return error
            }

        case .http3:
            do throws(HTTP3.Error) {
                _ = try HTTP.Message.Response<Never>(HTTP3.Field.Section(lines))
                return nil
            } catch {
                return error.fault
            }
        }
    }

    func trailers(_ fields: [(String, String)]) -> HTTP2.Error? {
        let lines = fields.map { HTTP2.Field(name: $0.0, value: $0.1) }
        switch self {
        case .http2:
            do throws(HTTP2.Error) {
                _ = try HTTP.Message.Trailers(HTTP2.Field.Section(lines))
                return nil
            } catch {
                return error
            }

        case .http3:
            do throws(HTTP3.Error) {
                _ = try HTTP.Message.Trailers(HTTP3.Field.Section(lines))
                return nil
            } catch {
                return error.fault
            }
        }
    }
}
