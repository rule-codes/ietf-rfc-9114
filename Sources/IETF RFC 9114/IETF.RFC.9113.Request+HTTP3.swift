public import IETF_RFC
public import IETF_RFC_9113

extension IETF.RFC.`9113`.Request {

    public init(_ section: IETF.RFC.`9114`.Field.Section) throws(IETF.RFC.`9114`.Error) {
        do throws(IETF.RFC.`9113`.Error) {
            try self.init(section.shared)
        } catch {
            throw IETF.RFC.`9114`.Error(error)
        }
        try section.checkValues()
        try section.checkAuthority(over: control.scheme)
    }
}
