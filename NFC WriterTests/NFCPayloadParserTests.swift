import XCTest
@testable import NFC_Writer

final class NFCPayloadParserTests: XCTestCase {
    func testParseTextRecordDecodesUTF8Payload() {
        let text = "Hello NFC"
        let languageCode = "en"

        var payload = Data([UInt8(languageCode.utf8.count) & 0x7F])
        payload.append(contentsOf: languageCode.utf8)
        payload.append(contentsOf: text.utf8)

        let parsed = NFCPayloadParser.parseTextRecord(payload: payload)

        XCTAssertEqual(parsed, text)
    }

    func testParseTextRecordDecodesUTF16Payload() {
        let text = "Scan सफल"
        let languageCode = "en"

        var payload = Data([0x80 | (UInt8(languageCode.utf8.count) & 0x7F)])
        payload.append(contentsOf: languageCode.utf8)
        payload.append(text.data(using: .utf16BigEndian)!)

        let parsed = NFCPayloadParser.parseTextRecord(payload: payload)

        XCTAssertEqual(parsed, text)
    }

    func testParseTextRecordReturnsNilWhenLanguageLengthIsInvalid() {
        let payload = Data([0x05, 0x65, 0x6E])

        let parsed = NFCPayloadParser.parseTextRecord(payload: payload)

        XCTAssertNil(parsed)
    }

    func testParseURIRecordAppliesKnownPrefix() {
        let body = "example.com/docs"
        var payload = Data([0x04])
        payload.append(contentsOf: body.utf8)

        let parsed = NFCPayloadParser.parseURIRecord(payload: payload)

        XCTAssertEqual(parsed, "https://\(body)")
    }

    func testParseURIRecordFallsBackToBodyForUnknownPrefixCode() {
        let body = "custom-scheme:value"
        var payload = Data([0xFF])
        payload.append(contentsOf: body.utf8)

        let parsed = NFCPayloadParser.parseURIRecord(payload: payload)

        XCTAssertEqual(parsed, body)
    }

    func testParseURIRecordReturnsNilForEmptyPayload() {
        let parsed = NFCPayloadParser.parseURIRecord(payload: Data())

        XCTAssertNil(parsed)
    }
}
