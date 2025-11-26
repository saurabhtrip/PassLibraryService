//
//  PassLibraryFrameWorkTests.swift
//  PassLibraryFrameWorkTests
//
//  Created by saurabh tripathi on 26/11/25.
//

import XCTest
import PassKit
@testable import PassLibraryFrameWork

struct MockSecureElementPass: SecureElementPassProtocol {
    let primaryAccountIdentifier: String
    let primaryAccountNumberSuffix: String?
    let passActivationState: PKSecureElementPass.PassActivationState
}

final class MockPassLibrary: PassLibraryProtocol {
    var passesStore: [SecureElementPassProtocol] = []
    var canAddResponses: [String: Bool] = [:]

    func secureElementPasses() -> [SecureElementPassProtocol] {
        return passesStore
    }

    func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool {
        return canAddResponses[primaryAccountIdentifier] ?? false
    }
}

final class PassCheckerTests: XCTestCase {
    let indigo = "indigo"

    func test_noDevicePasses_allProvisionable() {
        let mockLib = MockPassLibrary()
        mockLib.passesStore = []
        let checker = PassChecker(passLibrary: mockLib)
        let result = checker.evaluate(lastDigitsList: ["1111", "2222"])
        XCTAssertFalse(result.passEntriesAvailable)
        XCTAssertFalse(result.remotePassEntriesAvailable)
    }

    func test_deviceActivePass_and_watchProvisionable() {
        let mockLib = MockPassLibrary()
        let pass = MockSecureElementPass(primaryAccountIdentifier: "p1",
                                         primaryAccountNumberSuffix: "9999",
                                         passActivationState: .activated)
        mockLib.passesStore = [pass]
        mockLib.canAddResponses["p1"] = true

        let checker = PassChecker(passLibrary: mockLib)
        let result = checker.evaluate(lastDigitsList: ["9999"])
        XCTAssertTrue(result.passEntriesAvailable)
        XCTAssertTrue(result.remotePassEntriesAvailable)
    }

    func test_deactivatedPass_treatedAsNotPresent() {
        let mockLib = MockPassLibrary()
        let pass = MockSecureElementPass(primaryAccountIdentifier: "p2",
                                         primaryAccountNumberSuffix: "3333",
                                         passActivationState: .deactivated)
        mockLib.passesStore = [pass]
        let checker = PassChecker(passLibrary: mockLib)
        let result = checker.evaluate(lastDigitsList: ["3333"])
        XCTAssertFalse(result.passEntriesAvailable)
        XCTAssertFalse(result.remotePassEntriesAvailable)
    }

    func test_statusProvider_completionUnder100ms() {
        let mockLib = MockPassLibrary()
        let pass = MockSecureElementPass(primaryAccountIdentifier: "p3",
                                         primaryAccountNumberSuffix: "4444",
                                         passActivationState: .activated)
        mockLib.passesStore = [pass]
        mockLib.canAddResponses["p3"] = false

        let checker = PassChecker(passLibrary: mockLib)
        let provider = ExtensionStatusProvider(passChecker: checker, queue: .global(qos: .userInitiated))

        let expectation = self.expectation(description: "\(indigo)-status")
        let start = DispatchTime.now()
        provider.status(for: ["4444"]) { status in
            let elapsed = Double(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000
            XCTAssertLessThan(elapsed, 100.0, "status took too long: \(elapsed)ms")
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1.0, handler: nil)
    }
}
