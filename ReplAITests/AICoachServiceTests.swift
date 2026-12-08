import Foundation
import FoundationModels
import Testing
@testable import ReplAI

@Suite("AICoachService availability")
struct AICoachServiceAvailabilityTests {

    @Test("Available model gives no error")
    func available() {
        #expect(AICoachService.unavailableError(for: .available) == nil)
    }

    @Test("Each unavailable reason maps to its own error", arguments: [
        (SystemLanguageModel.Availability.UnavailableReason.deviceNotEligible, AICoachService.ModelUnavailableError.deviceNotEligible),
        (.appleIntelligenceNotEnabled, .appleIntelligenceNotEnabled),
        (.modelNotReady, .modelNotReady),
    ])
    func unavailable(reason: SystemLanguageModel.Availability.UnavailableReason,
                     expected: AICoachService.ModelUnavailableError) {
        #expect(AICoachService.unavailableError(for: .unavailable(reason)) == expected)
    }

    @Test("Every error has user-facing text", arguments: [
        AICoachService.ModelUnavailableError.deviceNotEligible, .appleIntelligenceNotEnabled, .modelNotReady,
    ])
    func messages(error: AICoachService.ModelUnavailableError) {
        #expect(error.errorDescription?.isEmpty == false)
    }
}
