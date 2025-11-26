//
//  RealSecureElementPass.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import Foundation
import PassKit

public struct RealSecureElementPass: SecureElementPassProtocol {
    private let underlying: PKSecureElementPass
    
    public init(_ pass: PKSecureElementPass) {
        self.underlying = pass
    }
    
    public var primaryAccountIdentifier: String {
        return underlying.primaryAccountIdentifier
    }
    
    public var primaryAccountNumberSuffix: String? {
        return Optional(underlying.primaryAccountNumberSuffix)
    }
    
    public var passActivationState: PKSecureElementPass.PassActivationState {
        return underlying.passActivationState
    }
}
