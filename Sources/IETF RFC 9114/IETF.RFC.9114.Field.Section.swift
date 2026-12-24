public import IETF_RFC
import IETF_RFC_3986
public import IETF_RFC_9110
public import IETF_RFC_9113

extension IETF.RFC.`9114`.Field {

    @frozen public struct Section: Hashable, Sendable {

        public let fields: [IETF.RFC.`9113`.Field]

        public init(_ fields: [IETF.RFC.`9113`.Field]) {
            self.fields = fields
        }
    }
}

extension IETF.RFC.`9114`.Field.Section {

    public init(_ request: IETF.RFC.`9113`.Request) throws(IETF.RFC.`9114`.Error) {
        do throws(IETF.RFC.`9113`.Error) {
            self.init(try IETF.RFC.`9113`.Field.Section(request).fields)
        } catch {
            throw IETF.RFC.`9114`.Error(error)
        }
        try checkValues()
        try checkAuthority(over: request.control.scheme)
    }

    public init<Content>(
        _ response: IETF.RFC.`9110`.Message.Response<Content>
    ) throws(IETF.RFC.`9114`.Error) {
        do throws(IETF.RFC.`9113`.Error) {
            self.init(try IETF.RFC.`9113`.Field.Section(response).fields)
        } catch {
            throw IETF.RFC.`9114`.Error(error)
        }
        try checkValues()
    }

    public init(_ trailers: IETF.RFC.`9110`.Message.Trailers) throws(IETF.RFC.`9114`.Error) {
        do throws(IETF.RFC.`9113`.Error) {
            self.init(try IETF.RFC.`9113`.Field.Section(trailers).fields)
        } catch {
            throw IETF.RFC.`9114`.Error(error)
        }
        try checkValues()
    }

    var shared: IETF.RFC.`9113`.Field.Section {
        IETF.RFC.`9113`.Field.Section(fields)
    }

    func checkValues() throws(IETF.RFC.`9114`.Error) {
        for field in fields where field.value.utf8.contains(where: Self.isControl) {
            guard let name = IETF.RFC.`9113`.Field.Pseudo(name: field.name) else {
                throw IETF.RFC.`9114`.Error(.value(field.value, name: field.name))
            }
            throw IETF.RFC.`9114`.Error(.invalid(name, value: field.value))
        }
    }

    func checkAuthority(over scheme: IETF.RFC.`3986`.URI.Scheme?) throws(IETF.RFC.`9114`.Error) {
        guard let scheme, scheme.isHTTP else { return }
        let authority = fields.first { $0.name == IETF.RFC.`9113`.Field.Pseudo.authority.name }?.value
        let hosts = fields.filter { $0.name == "host" }.map { $0.value }
        guard let named = authority ?? hosts.first else {
            throw IETF.RFC.`9114`.Error(.missing(.authority))
        }
        for host in hosts where host.isEmpty || host != named {
            throw IETF.RFC.`9114`.Error(.host(host))
        }
    }

    private static func isControl(_ byte: UInt8) -> Bool {
        (byte < 0x20 && byte != 0x09) || byte == 0x7F
    }
}
