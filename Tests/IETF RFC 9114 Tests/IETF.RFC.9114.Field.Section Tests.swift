import IETF_RFC_3986
import IETF_RFC_9110
import IETF_RFC_9113
import IETF_RFC_9114
import Testing

@Suite
struct `IETF.RFC.9114.Field.Section Tests` {

    private static let head = [
        (":method", "GET"), (":scheme", "https"), (":authority", "example.org"), (":path", "/"),
    ]

    @Test(arguments: ["a\u{01}b", "a\u{0B}b", "a\u{1F}b", "a\u{7F}b"])
    func `a value with another control character is refused by HTTP3 alone`(value: String) {
        let request = Self.head + [("x", value)]
        #expect(Version.http2.request(request) == nil)
        #expect(Version.http3.request(request) == .value(value, name: "x"))
        #expect(Version.http3.response([(":status", "200"), ("x", value)]) == .value(value, name: "x"))
        #expect(Version.http3.trailers([("x", value)]) == .value(value, name: "x"))
    }

    @Test(arguments: Version.allCases, ["\u{01}", "\u{0B}", "\u{1F}", "\u{7F}"])
    func `a pseudo-header field with another control character is refused by its own grammar`(
        version: Version,
        control: String
    ) {
        let connect = [
            (":method", "CONNECT"), (":protocol", "websocket"), (":scheme", "https"),
            (":authority", "example.org"), (":path", "/chat"),
        ]
        for (index, field) in connect.enumerated() {
            let value = field.1 + control + "a"
            var fields = connect
            fields[index].1 = value
            #expect(version.request(fields) != nil, "\(field.0)")
        }
        for name in [":scheme", ":authority", ":path"] {
            let fields = Self.head.map { $0.0 == name ? ($0.0, $0.1 + control + "a") : $0 }
            #expect(version.request(fields) != nil, "\(name)")
        }
        #expect(version.request([(":method", "CONNECT"), (":authority", "a\(control)b:443")]) != nil)
        #expect(version.response([(":status", "20" + control)]) == .invalid(.status, value: "20" + control))
    }

    @Test
    func `a tab and a byte above ASCII stay in a value`() {
        #expect(Version.http3.request(Self.head + [("x", "a\tb é")]) == nil)
    }

    @Test(arguments: ["http", "https", "HTTPS"])
    func `a request of HTTP names its authority`(scheme: String) {
        let request = [(":method", "GET"), (":scheme", scheme), (":path", "/")]
        #expect(Version.http2.request(request) == nil)
        #expect(Version.http3.request(request) == .missing(.authority))
        #expect(Version.http3.request(request + [("host", "example.org")]) == nil)
    }

    @Test
    func `a request of another scheme needs no authority`() {
        #expect(Version.http3.request([(":method", "GET"), (":scheme", "example"), (":path", "/")]) == nil)
    }

    @Test
    func `an empty Host is refused`() {
        let request = [(":method", "GET"), (":scheme", "https"), (":path", "/"), ("host", "")]
        #expect(Version.http3.request(request) == .host(""))
    }

    @Test(arguments: ["EXAMPLE.org", "example.org:443"])
    func `Host holds the same value as the authority`(host: String) {
        let request = Self.head + [("host", host)]
        #expect(Version.http2.request(request) == nil)
        #expect(Version.http3.request(request) == .host(host))
        #expect(Version.http3.request(Self.head + [("host", "example.org")]) == nil)
    }

    @Test
    func `two Host lines without an authority agree`() {
        let request = [(":method", "GET"), (":scheme", "https"), (":path", "/"), ("host", "a"), ("host", "b")]
        #expect(Version.http3.request(request) == .host("b"))
    }

    @Test(
        arguments: [
            [(":method", "GET"), (":scheme", "https"), (":authority", "example.org:8443"), (":path", "/a?b=c")],
            [(":method", "OPTIONS"), (":scheme", "https"), (":authority", "example.org"), (":path", "*")],
            [(":method", "CONNECT"), (":authority", "example.org:443")],
            [
                (":method", "CONNECT"), (":protocol", "websocket"), (":scheme", "https"),
                (":authority", "example.org"), (":path", "/chat"),
            ],
        ] as [[(String, String)]]
    )
    func `a request goes to RFC 9110 and back`(fields: [(String, String)]) throws {
        let section = HTTP3.Field.Section(fields)
        let request = try HTTP2.Request(section)
        let message = HTTP.Message.Request<Never>(request)
        let written = try HTTP2.Request(message, scheme: .https, protocol: request.control.protocol)
        #expect(try HTTP3.Field.Section(written) == section)
    }

    @Test
    func `a request with Host alone goes to RFC 9110 and back with its authority`() throws {
        let request = try HTTP2.Request(
            HTTP3.Field.Section([(":method", "GET"), (":scheme", "https"), (":path", "/a"), ("host", "example.org")])
        )
        let message = HTTP.Message.Request<Never>(request)
        #expect(message.target == .resource(try IETF.RFC.`3986`.URI("https://example.org/a")))
        let written = try HTTP3.Field.Section(HTTP2.Request(message, scheme: .https))
        #expect(written.fields.map(\.name) == [":method", ":scheme", ":authority", ":path", "host"])
    }

    @Test(arguments: ["103", "200", "404"])
    func `a response and an interim response go to RFC 9110 and back`(status: String) throws {
        let section = HTTP3.Field.Section([(":status", status), ("link", "</a>")])
        let response = try HTTP.Message.Response<Never>(section)
        #expect(try HTTP3.Field.Section(response) == section)
    }

    @Test
    func `trailers go to RFC 9110 and back`() throws {
        let section = HTTP3.Field.Section([("expires", "0"), ("x", "1")])
        #expect(try HTTP3.Field.Section(HTTP.Message.Trailers(section)) == section)
    }

    @Test
    func `HTTP3 rules hold when fields are written`() throws {
        let control = try HTTP2.Request(HTTP3.Field.Section(Self.head)).control
        let request = HTTP2.Request(control: control, headers: [HTTP.Field(name: try HTTP.Field.Name("x"), value: .init(unchecked: "a\u{01}"))])
        #expect(throws: HTTP3.Error(.value("a\u{01}", name: "x"))) { try HTTP3.Field.Section(request) }
        let nameless = HTTP2.Request(
            control: .resource(method: .get, scheme: .https, authority: nil, path: .asterisk)
        )
        #expect(throws: HTTP3.Error.self) { try HTTP3.Field.Section(nameless) }
        let response = HTTP.Message.Response<Never>(
            status: .ok,
            headers: [try HTTP.Field(name: "Connection", value: "close")]
        )
        #expect(throws: HTTP3.Error(.connection(name: "connection"))) { try HTTP3.Field.Section(response) }
    }

    @Test
    func `a response and trailers with another control character are not written`() throws {
        let field = HTTP.Field(name: try HTTP.Field.Name("x"), value: .init(unchecked: "a\u{01}b"))
        let response = HTTP.Message.Response<Never>(status: .ok, headers: [field])
        #expect(throws: HTTP3.Error(.value("a\u{01}b", name: "x"))) { try HTTP3.Field.Section(response) }
        #expect(throws: HTTP3.Error(.value("a\u{01}b", name: "x"))) {
            try HTTP3.Field.Section(HTTP.Message.Trailers([field]))
        }
    }

    @Test
    func `trailers with a field of one connection are not written`() throws {
        let trailers = HTTP.Message.Trailers([try HTTP.Field(name: "Connection", value: "close")])
        #expect(throws: HTTP3.Error(.connection(name: "connection"))) { try HTTP3.Field.Section(trailers) }
    }

    @Test
    func `a request without an authority is not written over https`() throws {
        let path = try HTTP2.Request.Path("/a")
        let request = HTTP2.Request(control: .resource(method: .get, scheme: .https, authority: nil, path: path))
        #expect(throws: HTTP3.Error(.missing(.authority))) { try HTTP3.Field.Section(request) }
    }
}
