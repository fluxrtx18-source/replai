import Testing
import Foundation
@testable import ReplAI

// MARK: - UsageTracker Tests

/// Tests run on MainActor because UsageTracker is @MainActor-isolated.
/// Each test gets a fresh ephemeral UserDefaults via a unique suite name.
@Suite("UsageTracker", .serialized)
@MainActor
struct UsageTrackerTests {

    private static func makeTracker() -> (UsageTracker, UserDefaults) {
        let suite = "com.replai.test.\(UUID().uuidString)"
        // UserDefaults(suiteName:) only returns nil for nil/empty names;
        // a UUID string guarantees a valid, unique suite. The ?? .standard
        // guard prevents a force-unwrap from failing the entire test suite
        // on the rare occasion the OS rejects the suite creation.
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let tracker = UsageTracker(defaults: defaults)
        return (tracker, defaults)
    }

    // MARK: - Initial state

    @Test("Starts with zero analyses")
    func initialCount() {
        let (tracker, _) = Self.makeTracker()
        #expect(tracker.analysisCount == 0)
    }

    // MARK: - Recording analyses

    @Test("Recording an analysis increments the count")
    func recordIncrements() {
        let (tracker, _) = Self.makeTracker()
        tracker.recordAnalysis()
        #expect(tracker.analysisCount == 1)
    }

    @Test("Recording multiple analyses tracks correctly")
    func multipleRecords() {
        let (tracker, _) = Self.makeTracker()
        tracker.recordAnalysis()
        tracker.recordAnalysis()
        #expect(tracker.analysisCount == 2)
    }

    // MARK: - Persistence via refresh

    @Test("Refresh reads persisted count from UserDefaults")
    func refreshReadsPersisted() {
        let (tracker, defaults) = Self.makeTracker()
        // Simulate external write (e.g. from Share Extension)
        defaults.set(2, forKey: "weeklyAnalysisCount")
        tracker.refresh()
        #expect(tracker.analysisCount == 2)
    }

    // MARK: - Week boundary (resetIfNewWeek)
    //
    // resetIfNewWeek() is the most critical logic in the class: it compares
    // Date.now against the stored weekStartDate at .weekOfYear granularity.
    // Tests exercise it by writing a known-old weekStartDate directly into
    // the injected UserDefaults — no Date injection or clock override needed.

    @Test("Count resets to zero when stored week start is in a previous week")
    func resetsAcrossWeekBoundary() {
        let (tracker, defaults) = Self.makeTracker()
        // Seed a count from last week so the boundary fires on refresh()
        let lastWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: .now)!
        defaults.set(7,        forKey: "weeklyAnalysisCount")
        defaults.set(lastWeek, forKey: "weekStartDate")
        tracker.refresh()
        #expect(tracker.analysisCount == 0)
    }

    @Test("Count is preserved when stored week start is within the current week")
    func preservesCountWithinSameWeek() {
        let (tracker, defaults) = Self.makeTracker()
        // Write the current time as week start → same week → no reset
        defaults.set(3,         forKey: "weeklyAnalysisCount")
        defaults.set(Date.now,  forKey: "weekStartDate")
        tracker.refresh()
        #expect(tracker.analysisCount == 3)
    }

}
