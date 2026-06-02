//
//  NFCPayloadParser.swift
//  NFC Writer
//

import Foundation

enum NFCPayloadParser {
    static func parseTextRecord(payload: Data) -> String? {
        guard payload.count > 1 else { return nil }

        // First byte: bit 7 = encoding (0 UTF-8, 1 UTF-16), bits 6...0 = language code length.
        let statusByte = payload[0]
        let languageCodeLength = Int(statusByte & 0x7F)
        let isUTF16 = (statusByte & 0x80) != 0

        guard payload.count > languageCodeLength + 1 else { return nil }

        let textData = payload.dropFirst(1 + languageCodeLength)
        if isUTF16 {
            return String(data: textData, encoding: .utf16BigEndian)
        }

        return String(data: textData, encoding: .utf8)
    }

    static func parseURIRecord(payload: Data) -> String? {
        guard !payload.isEmpty else { return nil }

        let prefixCode = payload[0]
        let uriData = payload.dropFirst()

        guard let uriString = String(data: uriData, encoding: .utf8) else { return nil }

        let prefixes: [String] = [
            "", "http://www.", "https://www.", "http://", "https://",
            "tel:", "mailto:", "ftp://anonymous:anonymous@", "ftp://ftp.",
            "ftps://", "sftp://", "smb://", "nfs://", "ftp://", "dav://",
            "news:", "telnet://", "imap:", "rtsp://", "urn:", "pop:",
            "sip:", "sips:", "tftp:", "btspp://", "btl2cap://", "btgoep://",
            "tcpobex://", "irdaobex://", "file://", "urn:epc:id:", "urn:epc:tag:",
            "urn:epc:pat:", "urn:epc:raw:", "urn:epc:", "urn:nfc:"
        ]

        if prefixCode < prefixes.count {
            return prefixes[Int(prefixCode)] + uriString
        }

        return uriString
    }
}
