import Foundation
import CryptoKit
import Security
import Testing
@testable import NollieCore

@Suite struct AppIdentityTests {
    @Test func onlyTheCurrentAppLinkSchemeIsAccepted() {
        #expect(AppIdentity.bundleID == "com.coreykozarski.nollie")
        #expect(AppIdentity.urlScheme == "nollie")
        #expect(AppIdentity.acceptsURLScheme("nollie"))
        #expect(!AppIdentity.acceptsURLScheme("other"))
        #expect(!AppIdentity.acceptsURLScheme(""))
        #expect(!AppIdentity.acceptsURLScheme(nil))
    }

    @Test func savedSignInsKeepTheirCurrentNamespaceAndProtection() {
        let query = KeychainRememberedSignInBackend.query(account: "signin.fixture")
        #expect(query[kSecAttrService as String] as? String == Keychain.baseBundleID + ".remembered")
        #expect(query[kSecAttrAccount as String] as? String == "signin.fixture")
        #expect(query[kSecAttrSynchronizable as String] as? Bool == false)
        #expect(Keychain.service == Keychain.baseBundleID + ".gateways")
        #expect(KeychainRememberedSignInBackend.protection as String == kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly as String)
        #expect(KeychainRememberedSignInBackend.accessFlags == .userPresence)
        #if os(macOS)
        #expect(query[kSecUseDataProtectionKeychain as String] as? Bool == true)
        #endif
    }

    @Test func theRequiredLicenseTravelsUnchangedInTheAppBundle() throws {
        let resource = try #require(Bundle.main.url(forResource: "LICENSE", withExtension: nil))
        let data = try Data(contentsOf: resource)
        let checksum = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        // The whole LICENSE travels with the app: Nollie's own notice, then the third-party notices, word for word.
        #expect(checksum == "f4844de83209a1a1a8a6c46933ff04d15a9e7e2c1cd75d1b1b3fa9d9f2a02bb9")
    }
}
