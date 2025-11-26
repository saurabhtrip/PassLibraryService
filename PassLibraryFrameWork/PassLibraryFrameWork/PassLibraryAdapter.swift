//
//  PassLibraryAdapter.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import PassKit
import Foundation

public final class PassLibraryAdapter: PassLibraryProtocol {
    private let library: PKPassLibrary

    public init(library: PKPassLibrary = .init()) {
        self.library = library
    }

    public func secureElementPasses() -> [SecureElementPassProtocol] {
        return library
            .passes(of: .secureElement)
            .compactMap { $0 as? PKSecureElementPass }
            .map { RealSecureElementPass($0) }
    }

    public func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool {
        return library.canAddSecureElementPass(primaryAccountIdentifier: primaryAccountIdentifier)
    }
}

