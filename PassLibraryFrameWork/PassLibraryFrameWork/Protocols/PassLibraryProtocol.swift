//
//  PassLibraryProtocol.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import Foundation

public protocol PassLibraryProtocol {
    func secureElementPasses() -> [SecureElementPassProtocol]
    func canAddSecureElementPass(primaryAccountIdentifier: String) -> Bool
}
