//
//  ExtensionStatusProvider.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import Foundation
import PassKit

public final class ExtensionStatusProvider {
    private let passChecker: PassChecker
    private let queue: DispatchQueue

    public init(passChecker: PassChecker, queue: DispatchQueue = .global(qos: .userInitiated)) {
        self.passChecker = passChecker
        self.queue = queue
    }

    public func status(for lastDigits: [String], completion: @escaping (PKIssuerProvisioningExtensionStatus) -> Void) {
        let start = DispatchTime.now()
        queue.async { [weak self] in
            guard let self = self else { return }
            let result = self.passChecker.evaluate(lastDigitsList: lastDigits)

            let status = PKIssuerProvisioningExtensionStatus()
            status.passEntriesAvailable = result.passEntriesAvailable
            status.remotePassEntriesAvailable = result.remotePassEntriesAvailable
            status.requiresAuthentication = result.requiresAuthentication

            DispatchQueue.main.async {
                completion(status)
                let elapsed = Double(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000
                #if DEBUG
                if elapsed > 80.0 {
                    NSLog("ExtensionStatusProvider: status took \(elapsed)ms")
                }
                #endif
            }
        }
    }
}
