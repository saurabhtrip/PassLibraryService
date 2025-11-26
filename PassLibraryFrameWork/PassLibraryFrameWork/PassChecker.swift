//
//  PassChecker.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import Foundation
import PassKit

public struct PassCheckResult {
    public let passEntriesAvailable: Bool
    public let remotePassEntriesAvailable: Bool
    public let requiresAuthentication: Bool
}

public final class PassChecker {
    private let passLibrary: PassLibraryProtocol

    public init(passLibrary: PassLibraryProtocol) {
        self.passLibrary = passLibrary
    }
    
    public func evaluate(lastDigitsList: [String]) -> PassCheckResult {
        let devicePasses = passLibrary.secureElementPasses()

        var suffixToPass: [String: SecureElementPassProtocol] = [:]
        for pass in devicePasses {
            if let suffix = pass.primaryAccountNumberSuffix?.trimmingCharacters(in: .whitespacesAndNewlines),
               !suffix.isEmpty {
                suffixToPass[suffix] = pass
            }
        }

        var passEntriesAvailable = false
        var remotePassEntriesAvailable = false

        for lastDigits in lastDigitsList {
            if let pass = suffixToPass[lastDigits] {
                if pass.passActivationState != .deactivated {
                    passEntriesAvailable = true
                    if passLibrary.canAddSecureElementPass(primaryAccountIdentifier: pass.primaryAccountIdentifier) {
                        remotePassEntriesAvailable = true
                    }
                }
            }
        }

        // requiresAuthentication is issuer-dependent; default false here
        return PassCheckResult(passEntriesAvailable: passEntriesAvailable,
                               remotePassEntriesAvailable: remotePassEntriesAvailable,
                               requiresAuthentication: false)
    }
}
