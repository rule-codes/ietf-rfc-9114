public import IETF_RFC
public import IETF_RFC_9113

extension IETF.RFC.`9114` {

    @frozen public struct Error: Swift::Error, Hashable {

        public let fault: IETF.RFC.`9113`.Error

        public init(_ fault: IETF.RFC.`9113`.Error) {
            self.fault = fault
        }
    }
}

extension IETF.RFC.`9114`.Error {

    public var isMalformed: Bool {
        fault.isMalformed
    }

    public var code: Code? {
        isMalformed ? .message : nil
    }
}
