//
//  SecureElementPassProtocol.swift
//  PassLibraryFrameWork
//
//  Created by saurabh tripathi on 26/11/25.
//

import Foundation
import PassKit

public protocol SecureElementPassProtocol {
    var primaryAccountIdentifier: String { get }
    var primaryAccountNumberSuffix: String? { get }
    var passActivationState: PKSecureElementPass.PassActivationState { get }
}
