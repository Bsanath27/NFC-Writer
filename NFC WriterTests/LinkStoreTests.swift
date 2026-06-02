import XCTest
@testable import NFC_Writer

final class LinkStoreTests: XCTestCase {
    private var suiteName: String!
    private var testDefaults: UserDefaults!

    override func setUpWithError() throws {
        try super.setUpWithError()
        suiteName = "LinkStoreTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            XCTFail("Could not create isolated UserDefaults suite")
            return
        }

        testDefaults = defaults
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDownWithError() throws {
        testDefaults.removePersistentDomain(forName: suiteName)
        testDefaults = nil
        suiteName = nil
        try super.tearDownWithError()
    }

    func testAddPersistsAndReloadsLinks() {
        let saveKey = "SavedNFCLinks.testAddPersistsAndReloadsLinks"
        let store = LinkStore(userDefaults: testDefaults, saveKey: saveKey)
        let first = makeLink(title: "Docs", url: "https://example.com/docs", timestamp: 1000)

        store.add(first)

        let reloadedStore = LinkStore(userDefaults: testDefaults, saveKey: saveKey)
        XCTAssertEqual(reloadedStore.links, [first])
    }

    func testRemovePersistsUpdatedCollection() {
        let saveKey = "SavedNFCLinks.testRemovePersistsUpdatedCollection"
        let store = LinkStore(userDefaults: testDefaults, saveKey: saveKey)
        let older = makeLink(title: "Older", url: "https://example.com/older", timestamp: 1000)
        let newer = makeLink(title: "Newer", url: "https://example.com/newer", timestamp: 2000)

        store.add(older)
        store.add(newer)
        store.remove(at: IndexSet(integer: 0))

        let reloadedStore = LinkStore(userDefaults: testDefaults, saveKey: saveKey)
        XCTAssertEqual(reloadedStore.links, [older])
    }

    func testInitLoadsPreviouslyPersistedLinks() throws {
        let saveKey = "SavedNFCLinks.testInitLoadsPreviouslyPersistedLinks"
        let expectedLinks = [
            makeLink(title: "One", url: "https://one.example", timestamp: 1000),
            makeLink(title: "Two", url: "https://two.example", timestamp: 2000)
        ]

        let encoded = try JSONEncoder().encode(expectedLinks)
        testDefaults.set(encoded, forKey: saveKey)

        let store = LinkStore(userDefaults: testDefaults, saveKey: saveKey)
        XCTAssertEqual(store.links, expectedLinks)
    }

    private func makeLink(title: String, url: String, timestamp: TimeInterval) -> LinkItem {
        var link = LinkItem(title: title, url: url, icon: "link", color: "blue")
        link.dateAdded = Date(timeIntervalSince1970: timestamp)
        return link
    }
}
