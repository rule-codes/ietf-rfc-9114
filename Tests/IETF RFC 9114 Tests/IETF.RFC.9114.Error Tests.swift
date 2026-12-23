import IETF_RFC_9113
import IETF_RFC_9114
import Testing

@Suite
struct `IETF.RFC.9114.Error Tests` {

    @Test
    func `a malformed message is answered with H3_MESSAGE_ERROR`() {
        #expect(HTTP3.Error(.missing(.method)).isMalformed)
        #expect(HTTP3.Error(.missing(.method)).code == .message)
        #expect(!HTTP3.Error(.switchingProtocols).isMalformed)
        #expect(HTTP3.Error(.switchingProtocols).code == nil)
    }
}
