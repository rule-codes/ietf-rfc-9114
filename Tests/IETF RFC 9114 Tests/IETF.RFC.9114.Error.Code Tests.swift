import IETF_RFC_9114
import Testing

@Suite
struct `IETF.RFC.9114.Error.Code Tests` {

    private static let table: [(UInt64, String)] = [
        (0x0100, "H3_NO_ERROR"), (0x0101, "H3_GENERAL_PROTOCOL_ERROR"), (0x0102, "H3_INTERNAL_ERROR"),
        (0x0103, "H3_STREAM_CREATION_ERROR"), (0x0104, "H3_CLOSED_CRITICAL_STREAM"),
        (0x0105, "H3_FRAME_UNEXPECTED"), (0x0106, "H3_FRAME_ERROR"), (0x0107, "H3_EXCESSIVE_LOAD"),
        (0x0108, "H3_ID_ERROR"), (0x0109, "H3_SETTINGS_ERROR"), (0x010A, "H3_MISSING_SETTINGS"),
        (0x010B, "H3_REQUEST_REJECTED"), (0x010C, "H3_REQUEST_CANCELLED"), (0x010D, "H3_REQUEST_INCOMPLETE"),
        (0x010E, "H3_MESSAGE_ERROR"), (0x010F, "H3_CONNECT_ERROR"), (0x0110, "H3_VERSION_FALLBACK"),
    ]

    @Test
    func `every code of section 8.1 reads and writes`() {
        #expect(HTTP3.Error.Code.allCases.map(\.rawValue) == Self.table.map(\.0))
        for (value, name) in Self.table {
            let code = HTTP3.Error.Code(rawValue: value)
            #expect(code.isDefined)
            #expect(!code.isReserved)
            #expect(code.meaning == code)
            #expect(code.description == name)
        }
    }

    @Test(arguments: [0x21, 0x40, 0x5F, 0x1F * 1000 + 0x21] as [UInt64])
    func `a reserved code means no error`(value: UInt64) {
        let code = HTTP3.Error.Code(rawValue: value)
        #expect(code.isReserved)
        #expect(!code.isDefined)
        #expect(code.meaning == .none)
        #expect(code.rawValue == value)
    }

    @Test(arguments: [0, 0x20, 0x22, 0x00FF, 0x0111, .max] as [UInt64])
    func `an unknown code means no error and keeps its value`(value: UInt64) {
        let code = HTTP3.Error.Code(rawValue: value)
        #expect(!code.isDefined)
        #expect(code.meaning == .none)
        #expect(code.rawValue == value)
    }

    @Test
    func `a code without a name is written in hexadecimal`() {
        #expect(HTTP3.Error.Code(rawValue: 0x21).description == "0x21")
    }
}
