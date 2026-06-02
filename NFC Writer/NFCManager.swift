//
//  NFCManager.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import Foundation
import CoreNFC
import UIKit
import Combine

class NFCManager: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    @Published var scannedMessage: String = ""
    @Published var isScanning: Bool = false
    @Published var errorMessage: String?
    @Published var lastScannedMessages: [ScannedMessage] = []
    
    private var pendingWriteLink: LinkItem?
    
    var readerSession: NFCNDEFReaderSession?
    var writeMessage: String?
    
    // MARK: - Write Functions
    
    func write(message: String) {
        switch NFCInputValidator.validateText(message) {
        case .success(let validatedMessage):
            startSession(alertMessage: String(localized: "nfc.session.writeText.prompt"))
            self.writeMessage = validatedMessage
            self.pendingWriteLink = nil
        case .failure(let error):
            handleError(error.message, hapticType: .error)
        }
    }
    
    func writeLink(_ link: LinkItem) {
        switch NFCInputValidator.validateURL(link.url) {
        case .success(let normalizedURL):
            var validatedLink = link
            validatedLink.url = normalizedURL
            startSession(alertMessage: String(localized: "nfc.session.writeLink.prompt"))
            self.pendingWriteLink = validatedLink
            self.writeMessage = nil
        case .failure(let error):
            handleError(error.message, hapticType: .error)
        }
    }
    
    func scan() {
        startSession(alertMessage: String(localized: "nfc.session.scan.prompt"))
        self.writeMessage = nil
        self.pendingWriteLink = nil
    }
    
    private func startSession(alertMessage: String) {
        guard NFCNDEFReaderSession.readingAvailable else {
            handleError(String(localized: "nfc.error.unavailable"), hapticType: .error)
            return
        }
        
        readerSession?.invalidate()
        
        DispatchQueue.main.async {
            self.isScanning = true
            self.errorMessage = nil
        }
        
        readerSession = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
        readerSession?.alertMessage = alertMessage
        readerSession?.begin()
    }
    
    // MARK: - NFCNDEFReaderSessionDelegate
    
    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            self.isScanning = false
            // Ignore user cancellation error
            if let nfcError = error as? NFCReaderError, nfcError.code != .readerSessionInvalidationErrorUserCanceled {
                self.errorMessage = error.localizedDescription
            }
            self.readerSession = nil
        }
    }
    
    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        // Not used (we use didDetect tags)
    }
    
    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        if tags.count > 1 {
            session.alertMessage = String(localized: "nfc.error.multipleTags")
            session.restartPolling()
            return
        }

        guard let tag = tags.first else {
            let noTagMessage = String(localized: "nfc.error.noTag")
            session.invalidate(errorMessage: noTagMessage)
            handleError(noTagMessage, hapticType: .error)
            return
        }
        
        session.connect(to: tag) { [weak self] (error: Error?) in
            guard let self = self else { return }
            
            if let error = error {
                let connectionError = String(
                    format: String(localized: "nfc.error.connectionFormat"),
                    error.localizedDescription
                )
                session.invalidate(errorMessage: connectionError)
                self.handleError(error.localizedDescription, hapticType: .error)
                return
            }
            
            // Check if we are writing or reading
            if let link = self.pendingWriteLink {
                self.writeToTag(tag: tag, session: session, message: nil, link: link)
            } else if let message = self.writeMessage {
                self.writeToTag(tag: tag, session: session, message: message, link: nil)
            } else {
                self.readTag(tag: tag, session: session)
            }
        }
    }
    
    // MARK: - Read
    
    private func readTag(tag: NFCNDEFTag, session: NFCNDEFReaderSession) {
        tag.queryNDEFStatus { [weak self] (status: NFCNDEFStatus, capacity: Int, error: Error?) in
            guard let self = self else { return }
            
            if let error = error {
                let readError = String(
                    format: String(localized: "nfc.error.readFormat"),
                    error.localizedDescription
                )
                session.invalidate(errorMessage: readError)
                self.handleError(error.localizedDescription, hapticType: .error)
                return
            }
            
            if status == .notSupported {
                let notSupported = String(localized: "nfc.error.tagNotSupported")
                session.invalidate(errorMessage: notSupported)
                self.handleError(notSupported, hapticType: .error)
                return
            }
            
            tag.readNDEF { [weak self] (message: NFCNDEFMessage?, error: Error?) in
                guard let self = self else { return }
                
                if let error = error {
                    let readError = String(
                        format: String(localized: "nfc.error.readFormat"),
                        error.localizedDescription
                    )
                    session.invalidate(errorMessage: readError)
                    self.handleError(error.localizedDescription, hapticType: .error)
                    return
                }
                
                if let message = message {
                    self.processScannedMessage(message)
                    session.alertMessage = String(localized: "nfc.scan.success")
                    session.invalidate()
                    self.triggerHaptic(.success)
                    
                    DispatchQueue.main.async {
                        self.isScanning = false
                    }
                } else {
                    session.invalidate(errorMessage: String(localized: "nfc.error.noMessage"))
                }
            }
        }
    }
    
    private func processScannedMessage(_ message: NFCNDEFMessage) {
        var fullText = ""
        
        for record in message.records {
            // Check for Text Record
            if let type = String(data: record.type, encoding: .utf8), type == "T" {
                if let text = parseTextRecord(payload: record.payload) {
                    fullText += text + "\n"
                }
            }
            // Check for URI Record
            else if let type = String(data: record.type, encoding: .utf8), type == "U" {
                if let uri = parseURIRecord(payload: record.payload) {
                    fullText += uri + "\n"
                }
            }
        }
        
        let trimmed = fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            DispatchQueue.main.async {
                self.scannedMessage = trimmed
                let newMessage = ScannedMessage(text: trimmed, timestamp: Date())
                self.lastScannedMessages.insert(newMessage, at: 0)
            }
        }
    }

    private func writeToTag(tag: NFCNDEFTag, session: NFCNDEFReaderSession, message: String?, link: LinkItem?) {
        tag.queryNDEFStatus { [weak self] (status: NFCNDEFStatus, capacity: Int, error: Error?) in
            guard let self = self else { return }
            
            if let error = error {
                let queryError = String(
                    format: String(localized: "nfc.error.queryFormat"),
                    error.localizedDescription
                )
                session.invalidate(errorMessage: queryError)
                self.handleError(error.localizedDescription, hapticType: .error)
                return
            }
            
            switch status {
            case .notSupported:
                let notSupported = String(localized: "nfc.error.tagNoNdef")
                session.invalidate(errorMessage: notSupported)
                self.handleError(notSupported, hapticType: .error)
                return
            case .readOnly:
                let readOnly = String(localized: "nfc.error.readOnly")
                session.invalidate(errorMessage: readOnly)
                self.handleError(readOnly, hapticType: .error)
                return

            case .readWrite:
                break // Ready to write
            @unknown default:
                let unknownStatus = String(localized: "nfc.error.unknownStatus")
                session.invalidate(errorMessage: unknownStatus)
                self.handleError(unknownStatus, hapticType: .error)
                return
            }
            
            var ndefPayload: NFCNDEFPayload?
            
            if let link = link {
                ndefPayload = self.createURIPayload(from: link.url)
            } else if let text = message {
                ndefPayload = self.createTextPayload(from: text)
            }
            
            guard let payload = ndefPayload else {
                session.invalidate(errorMessage: String(localized: "nfc.error.payloadCreate"))
                return
            }
            
            let ndefMessage = NFCNDEFMessage(records: [payload])

            if capacity > 0 && ndefMessage.length > capacity {
                let tooLarge = String(localized: "nfc.error.tagCapacity")
                session.invalidate(errorMessage: tooLarge)
                self.handleError(tooLarge, hapticType: .error)
                return
            }
            
            tag.writeNDEF(ndefMessage) { [weak self] (error: Error?) in
                guard let self = self else { return }
                
                if let error = error {
                    let writeError = String(
                        format: String(localized: "nfc.error.writeFormat"),
                        error.localizedDescription
                    )
                    session.invalidate(errorMessage: writeError)
                    self.handleError(error.localizedDescription, hapticType: .error)
                    return
                }
                
                DispatchQueue.main.async {
                    if let link = link {
                        self.scannedMessage = String(
                            format: String(localized: "nfc.write.success.link"),
                            link.title
                        )
                    } else {
                        self.scannedMessage = String(
                            format: String(localized: "nfc.write.success.text"),
                            message ?? ""
                        )
                    }
                    
                    self.isScanning = false
                    self.writeMessage = nil
                    self.pendingWriteLink = nil
                    self.readerSession = nil
                    self.triggerHaptic(.success)
                }
                
                session.alertMessage = String(localized: "nfc.write.success.alert")
                session.invalidate()
            }
        }
    }
    
    // MARK: - Payload Creators
    
    private func createTextPayload(from text: String) -> NFCNDEFPayload {
        let languageCode = "en"
        let languageCodeData = languageCode.data(using: .utf8)!
        let textData = text.data(using: .utf8)!
        
        let statusByte: UInt8 = UInt8(languageCodeData.count) & 0x7F
        
        var payload = Data()
        payload.append(statusByte)
        payload.append(languageCodeData)
        payload.append(textData)
        
        return NFCNDEFPayload(
            format: .nfcWellKnown,
            type: Data([0x54]), // "T"
            identifier: Data(),
            payload: payload
        )
    }
    
    private func createURIPayload(from urlString: String) -> NFCNDEFPayload? {
        // Simple URI record creation
        // We need to identify the prefix (http://, https://, etc)
        // and map it to the NDEF URI Identifier Code
        
        let prefixes: [(code: UInt8, prefix: String)] = [
            (0x01, "http://www."),
            (0x02, "https://www."),
            (0x03, "http://"),
            (0x04, "https://"),
            (0x05, "tel:"),
            (0x06, "mailto:"),
            (0x0D, "ftp://"),
            (0x1D, "file://")
        ]
        
        var prefixCode: UInt8 = 0x00 // No prefix
        var payloadContent = urlString
        
        for p in prefixes {
            if urlString.hasPrefix(p.prefix) {
                prefixCode = p.code
                payloadContent = String(urlString.dropFirst(p.prefix.count))
                break
            }
        }
        
        guard let contentData = payloadContent.data(using: .utf8) else { return nil }
        
        var payload = Data()
        payload.append(prefixCode)
        payload.append(contentData)
        
        return NFCNDEFPayload(
            format: .nfcWellKnown,
            type: Data([0x55]), // "U"
            identifier: Data(),
            payload: payload
        )
    }
    
    // MARK: - Private Helper Methods for Parsing
    
    private func parseTextRecord(payload: Data) -> String? {
        NFCPayloadParser.parseTextRecord(payload: payload)
    }
    
    private func parseURIRecord(payload: Data) -> String? {
        NFCPayloadParser.parseURIRecord(payload: payload)
    }
    
    // MARK: - Helper Methods
    
    private func handleError(_ message: String, hapticType: UINotificationFeedbackGenerator.FeedbackType) {
        DispatchQueue.main.async {
            self.isScanning = false
            self.errorMessage = message
            self.triggerHaptic(hapticType)
        }
    }
    
    // MARK: - Haptic Feedback
    
    private func triggerHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    // MARK: - Data Models
    
    struct ScannedMessage: Identifiable, Equatable {
        let id = UUID()
        let text: String
        let timestamp: Date
    }
}
