import IETF_RFC_9110
import IETF_RFC_9113
import IETF_RFC_9114
import Testing

@Suite
struct `IETF.RFC.9114.Field.Section Law Tests` {

    private static let head = [
        (":method", "GET"), (":scheme", "https"), (":authority", "example.org"), (":path", "/"),
    ]

    @Test(arguments: Version.allCases)
    func `a well formed message of each kind is accepted`(version: Version) {
        #expect(version.request(Self.head + [("accept", "*/*"), ("te", "trailers")]) == nil)
        #expect(version.request([(":method", "CONNECT"), (":authority", "example.org:443")]) == nil)
        #expect(version.response([(":status", "100")]) == nil)
        #expect(version.response([(":status", "200"), ("content-length", "1")]) == nil)
        #expect(version.trailers([("expires", "0")]) == nil)
    }

    @Test(arguments: Version.allCases)
    func `the pseudo-header fields of a request are bound`(version: Version) {
        #expect(version.request(Self.head + [(":path", "/")]) == .repeated(.path))
        #expect(version.request(Self.head + [(":status", "200")]) == .misplaced(.status))
        #expect(version.request(Self.head + [(":version", "3")]) == .undefined(pseudo: ":version"))
        #expect(version.request([(":method", "GET"), ("a", "1"), (":path", "/")]) == .late(.path))
        #expect(version.request([(":scheme", "https"), (":path", "/")]) == .missing(.method))
        #expect(version.request([(":method", "GET"), (":path", "/")]) == .missing(.scheme))
        #expect(version.request([(":method", "GET"), (":scheme", "https")]) == .missing(.path))
    }

    @Test(arguments: Version.allCases)
    func `CONNECT has an authority with a port and neither scheme nor path`(version: Version) {
        #expect(version.request([(":method", "CONNECT")]) == .missing(.authority))
        #expect(
            version.request([(":method", "CONNECT"), (":authority", "example.org")])
                == .invalid(.authority, value: "example.org")
        )
        #expect(
            version.request([(":method", "CONNECT"), (":scheme", "https"), (":authority", "example.org:443")])
                == .misplaced(.scheme)
        )
        #expect(
            version.request([(":method", "CONNECT"), (":authority", "example.org:443"), (":path", "/")])
                == .misplaced(.path)
        )
    }

    @Test(arguments: Version.allCases)
    func `a response has one status and trailers have none`(version: Version) {
        #expect(version.response([]) == .missing(.status))
        #expect(version.response([(":status", "200"), (":status", "200")]) == .repeated(.status))
        #expect(version.response([(":status", "101")]) == .switchingProtocols)
        #expect(version.response([(":status", "20")]) == .invalid(.status, value: "20"))
        #expect(version.trailers([(":status", "200")]) == .misplaced(.status))
    }

    @Test(arguments: Version.allCases)
    func `names are lowercase tokens`(version: Version) {
        #expect(version.request(Self.head + [("Accept", "*/*")]) == .uppercase(name: "Accept"))
        #expect(version.request(Self.head + [("a b", "1")]) == .name("a b", .invalidCharacter(0x20)))
    }

    @Test(arguments: Version.allCases)
    func `fields of one connection and other uses of TE are refused`(version: Version) {
        for name in ["connection", "proxy-connection", "keep-alive", "transfer-encoding", "upgrade"] {
            #expect(version.request(Self.head + [(name, "a")]) == .connection(name: name))
        }
        #expect(version.request(Self.head + [("te", "gzip")]) == .te("gzip"))
        #expect(version.response([(":status", "200"), ("te", "trailers")]) == .te("trailers"))
        #expect(version.trailers([("te", "trailers")]) == .te("trailers"))
    }

    @Test(arguments: Version.allCases)
    func `a value holds no NUL, LF or CR and no blank at an end`(version: Version) {
        for value in ["a\0b", "a\nb", "a\rb", " a", "a\t"] {
            #expect(version.request(Self.head + [("x", value)]) == .value(value, name: "x"))
        }
    }

    @Test(arguments: Version.allCases)
    func `lengths that do not agree are refused`(version: Version) {
        #expect(
            version.request(Self.head + [("content-length", "1"), ("content-length", "2")])
                == .contentLength(["1", "2"])
        )
    }

    @Test(arguments: Version.allCases)
    func `a Host that names another authority is refused`(version: Version) {
        #expect(version.request(Self.head + [("host", "example.com")]) == .host("example.com"))
    }
}
