import XCTest
import Darwin
@testable import UsageMonitorCore

final class AntigravityCLIProcessTests: XCTestCase {
    func testTransientRetryIsBoundedAndNeverReplaysDenials() throws {
        typealias Failure = AntigravityCLIProcess.Failure
        var count = 0
        let result: Int = try AntigravityUsageService.readQuota(isCancelled: { false }) {
            count += 1
            if count == 1 { throw Failure.timedOut }
            return 42
        }
        XCTAssertEqual(result, 42)
        XCTAssertEqual(count, 2)
        for failure in [Failure.authenticationRequired, .rateLimited(retryAfter: nil), .invalidReport,
                        .accountRegionUnavailable, .cancelled, .transientNetwork] {
            count = 0
            XCTAssertThrowsError(try AntigravityUsageService.readQuota(isCancelled: { false }) { () -> Int in
                count += 1
                throw failure
            })
            XCTAssertEqual(count, failure == .transientNetwork ? 2 : 1)
        }
        XCTAssertEqual(AntigravityCLIProcess.reportFailure(Data(#"{"status":"ERROR","error":"context deadline exceeded"}"#.utf8)), .transientNetwork)
    }

    func testBothVerifiedGenerationsKeepIdentityAndUsageSeparate() {
        for version in ["1.2.13", "1.6.4"] {
            XCTAssertEqual(AntigravityTerminal.identity(in: "Antigravity CLI \(version)\nsynthetic@example.com (Google AI Pro)"), "synthetic@example.com")
        }
        XCTAssertEqual(AntigravityCLIProcess.arguments, ["--log-file", "/dev/null", "usage", "--json"])
        XCTAssertEqual(Array(AntigravityCLIProcess.legacyArguments[2...3]), ["--print", "/usage"])
    }

    func testUsageSubcommandSignInFailure() throws {
        let fixture = try Fixture("echo 'Error: Please sign in to view account usage.' >&2; exit 1")
        defer { fixture.remove() }
        XCTAssertThrowsError(try fixture.runner().run()) {
            XCTAssertEqual($0 as? AntigravityCLIProcess.Failure, .authenticationRequired)
        }
    }

    func testFireUsesSingleFixedTurnAndNeverReplays() throws {
        let fixture = try Fixture("""
        test "$AGY_CLI_DISABLE_AUTO_UPDATE" = true || exit 1
        test "$*" = "--log-file /dev/null --no-server --disable-slash-commands --model gemini-4-neon-low --print Reply only OK. --output-format json --print-timeout 30s" || exit 2
        test ! -f sent || exit 3
        touch sent
        echo '{"status":"SUCCESS","num_turns":1,"usage":{"total_tokens":7}}'
        """)
        defer { fixture.remove() }
        try fixture.runner().fireOnce(isCancelled: { false })
        let empty = try Fixture("echo '\(validJSON)'")
        defer { empty.remove() }
        XCTAssertThrowsError(try empty.runner().fireOnce(isCancelled: { false }))
        XCTAssertThrowsError(try fixture.runner().fireOnce(isCancelled: { true })) {
            XCTAssertEqual($0 as? AntigravityCLIProcess.Failure, .cancelled)
        }
    }

    private struct Fixture {
        let root: URL
        let executable: URL

        init(_ body: String) throws {
            root = FileManager.default.temporaryDirectory.appendingPathComponent("minget-agy-process-\(UUID().uuidString)")
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            for name in ["home", "appdata", "work"] {
                try FileManager.default.createDirectory(at: root.appendingPathComponent(name),
                                                        withIntermediateDirectories: false)
            }
            executable = root.appendingPathComponent("fixture.sh")
            try ("#!/bin/sh\n" + body + "\n").write(to: executable, atomically: true, encoding: .utf8)
            XCTAssertEqual(chmod(executable.path, 0o700), 0)
        }

        func runner(timeout: TimeInterval = 2) -> AntigravityCLIProcess {
            AntigravityCLIProcess(executable: executable,
                home: root.appendingPathComponent("home"),
                appData: root.appendingPathComponent("appdata"),
                workingDirectory: root.appendingPathComponent("work"), timeout: timeout, sandboxed: false)
        }

        func remove() { try? FileManager.default.removeItem(at: root) }
    }

    private let validJSON = """
    {"status":"SUCCESS","num_turns":0,"usage":{"input_tokens":0,"output_tokens":0,"thinking_tokens":0,"cache_read_tokens":0,"total_tokens":0},"command":{"name":"usage","data":{"groups":[{"name":"Synthetic","buckets":[{"id":"weekly","window":"weekly","remaining_fraction":0.25}]}]}}}
    """

    func testFixedArgumentsIsolatedEnvironmentAndParsedReport() throws {
        let fixture = try Fixture("""
        test "$(basename "$HOME")" = home || exit 7
        test "$ANTIGRAVITY_APP_DATA_DIR" = "$(dirname "$HOME")/appdata" || exit 8
        test "$(basename "$(pwd)")" = work || exit 9
        test "$1" = "--log-file" && test "$2" = "/dev/null" || exit 10
        test "$3" = "usage" && test "$4" = "--json" && test "$#" = 4 || exit 11
        echo 'synthetic diagnostic' >&2
        echo '\(validJSON)'
        """)
        defer { fixture.remove() }
        let result = try fixture.runner(timeout: 5).run()
        XCTAssertEqual(result.groups.first?.buckets.first?.remainingFraction, 0.25)
        XCTAssertTrue(result.stderrWasPresent)
    }

    func testNonZeroExitCannotPublishAValidLookingReport() throws {
        let fixture = try Fixture("echo '\(validJSON)'\nexit 3")
        defer { fixture.remove() }
        XCTAssertThrowsError(try fixture.runner().run()) { error in
            XCTAssertEqual(error as? AntigravityCLIProcess.Failure, .nonZeroExit)
        }
    }
    func testExplicitRegionEligibilityErrorHasAUsefulCategoryBeforeNonZeroExit() throws {
        let fixture = try Fixture(#"echo '{"status":"ERROR","error":"Eligibility check failed: Your current account is not eligible for Antigravity, because it is not currently available in your location."}'; exit 1"#)
        defer { fixture.remove() }
        XCTAssertThrowsError(try fixture.runner().run()) {
            XCTAssertEqual($0 as? AntigravityCLIProcess.Failure, .accountRegionUnavailable)
        }
    }
    func testRegionClassificationRequiresErrorStatusAndSpecificEligibilityMessage() throws {
        for root in [
            ["status": "SUCCESS", "error": "Eligibility check failed: not currently available in your location"],
            ["status": "ERROR", "error": "Eligibility check failed: age verification required"],
            ["status": "ERROR", "error": "not currently available in your location"],
            ["status": "ERROR", "error": 123]
        ] as [[String: Any]] {
            XCTAssertNil(AntigravityCLIProcess.reportFailure(try JSONSerialization.data(withJSONObject: root)))
        }
    }

    func testTotalTimeoutCoversWaitingBeforeAnyReport() throws {
        let fixture = try Fixture("sleep 5")
        defer { fixture.remove() }
        let started = ProcessInfo.processInfo.systemUptime
        XCTAssertThrowsError(try fixture.runner(timeout: 0.15).run()) { error in
            XCTAssertEqual(error as? AntigravityCLIProcess.Failure, .timedOut)
        }
        XCTAssertLessThan(ProcessInfo.processInfo.systemUptime - started, 2)
    }

    func testOutputLimitAndCancellation() throws {
        let fixture = try Fixture("/usr/bin/yes x | /usr/bin/head -c 1100000")
        defer { fixture.remove() }
        XCTAssertThrowsError(try fixture.runner().run()) { error in
            XCTAssertEqual(error as? AntigravityCLIProcess.Failure, .outputTooLarge)
        }
        XCTAssertThrowsError(try fixture.runner().run(isCancelled: { true })) { error in
            XCTAssertEqual(error as? AntigravityCLIProcess.Failure, .cancelled)
        }
    }

    func testRejectsMissingDirectories() throws {
        let fixture = try Fixture("exit 0")
        defer { fixture.remove() }
        let runner = AntigravityCLIProcess(executable: fixture.executable,
            home: fixture.root.appendingPathComponent("missing"),
            appData: fixture.root.appendingPathComponent("appdata"),
            workingDirectory: fixture.root.appendingPathComponent("work"))
        XCTAssertThrowsError(try runner.run()) { error in
            XCTAssertEqual(error as? AntigravityCLIProcess.Failure, .invalidEnvironment)
        }
    }

    func testAuthenticationWaitIsStoppedBeforeTotalTimeout() throws {
        let fixture = try Fixture("echo 'Authentication required.' >&2\nsleep 5")
        defer { fixture.remove() }
        let started = ProcessInfo.processInfo.systemUptime
        XCTAssertThrowsError(try fixture.runner(timeout: 3).run()) {
            XCTAssertEqual($0 as? AntigravityCLIProcess.Failure, .authenticationRequired)
        }
        XCTAssertLessThan(ProcessInfo.processInfo.systemUptime - started, 2)
    }
}
