public import IETF_RFC
public import IETF_RFC_9110
import IETF_RFC_9113

extension IETF.RFC.`9110`.Message.Response {

    public init(
        _ section: IETF.RFC.`9114`.Field.Section,
        content: Content? = nil,
        trailers: IETF.RFC.`9110`.Message.Trailers = []
    ) throws(IETF.RFC.`9114`.Error) {
        do throws(IETF.RFC.`9113`.Error) {
            try self.init(section.shared, content: content, trailers: trailers)
        } catch {
            throw IETF.RFC.`9114`.Error(error)
        }
        try section.checkValues()
    }
}
