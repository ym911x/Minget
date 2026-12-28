import Foundation

public protocol AntigravityUsageReading: Sendable {
    func read(connection: AntigravityConnection, home: URL, previousPlan: AntigravityPlanObservation?) async throws -> AntigravitySnapshot
}

private final class AntigravityCancellation: @unchecked Sendable {
    private let lock = NSLock()
    private var cancelled = false
    private var started = false, finished = false
    private let joined = DispatchSemaphore(value: 0)
    func begin() -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard !cancelled else { return false }; started = true; return true
    }
    func finish() { lock.lock(); finished = true; lock.unlock(); joined.signal() }
    func cancel() {
        lock.lock(); cancelled = true; let mustJoin = started && !finished; lock.unlock()
        // The worker never needs the main actor to kill/reap its child. App shutdown
        // can therefore wait here even while AppKit is waiting for termination.
        if mustJoin { _ = joined.wait(timeout: .now() + 2) }
    }
    func value() -> Bool { lock.lock(); defer { lock.unlock() }; return cancelled }
}

public extension AntigravityUsageReading {
    func read(connection: AntigravityConnection, home: URL) async throws -> AntigravitySnapshot {
        try await read(connection: connection, home: home, previousPlan: nil)
    }
}

public protocol GeminiFiring: Sendable {
    func fireOnce(connection: AntigravityConnection, home: URL) async throws
}

public struct AntigravityUsageService: AntigravityUsageReading, GeminiFiring {
    public func fireOnce(connection: AntigravityConnection, home: URL) async throws {
        let expected = AntigravityProfileStore().home(connection.uuid)
        guard home.path == expected.path, home.path == home.resolvingSymlinksInPath().path else {
            throw AntigravityCLIProcess.Failure.invalidEnvironment
        }
        let cancellation = AntigravityCancellation()
        try await withTaskCancellationHandler(operation: {
            try Task.checkCancellation()
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                DispatchQueue.global(qos: .userInitiated).async {
                    guard cancellation.begin() else { continuation.resume(throwing: CancellationError()); return }
                    defer { cancellation.finish() }
                    let environment = AntigravityCLIEnvironment(executable: AntigravityCLILocator.executable, home: home)
                    let process = AntigravityCLIProcess(executable: environment.executable, home: home,
                        appData: environment.appData, workingDirectory: environment.workspace, timeout: 40)
                    continuation.resume(with: Result { try process.fireOnce(isCancelled: cancellation.value) })
                }
            }
        }, onCancel: { cancellation.cancel() })
    }

    public init() {}

    // Retry only idempotent reads. A new process gets its own bounded deadline.
    static func readQuota<T>(isCancelled: () -> Bool, attempt: () throws -> T) throws -> T {
        do { return try attempt() }
        catch let failure as AntigravityCLIProcess.Failure where failure == .timedOut || failure == .transientNetwork {
            for _ in 0..<10 {
                if isCancelled() { throw CancellationError() }
                Thread.sleep(forTimeInterval: 0.05)
            }
            guard !isCancelled() else { throw CancellationError() }
            return try attempt()
        }
    }
    public func read(connection: AntigravityConnection, home: URL, previousPlan: AntigravityPlanObservation?) async throws -> AntigravitySnapshot {
        let cancellation = AntigravityCancellation()
        return try await withTaskCancellationHandler(operation: {
            try Task.checkCancellation()
            return try await withCheckedThrowingContinuation { continuation in
                DispatchQueue.global(qos: .utility).async {
                    guard cancellation.begin() else { continuation.resume(throwing: CancellationError()); return }
                    defer { cancellation.finish() }
                    do {
                        let environment = AntigravityCLIEnvironment(executable: AntigravityCLILocator.executable, home: home)
                        guard !cancellation.value() else { throw CancellationError() }
                        // A committed profile must already exist. Never recreate one after disconnect.
                        guard FileManager.default.fileExists(atPath: home.path) else { throw AntigravityCLIProcess.Failure.invalidEnvironment }
                        let process = AntigravityCLIProcess(executable: environment.executable, home: environment.home,
                            appData: environment.appData, workingDirectory: environment.workspace, timeout: 12)
                        let output = try Self.readQuota(isCancelled: cancellation.value) {
                            try process.run(isCancelled: cancellation.value)
                        }
                        let fetchedAt = Date()
                        let plan: AntigravityPlanObservation
                        if let previousPlan, previousPlan.isRecent(at: fetchedAt) {
                            plan = previousPlan
                        } else {
                            let session = AntigravityLoginSession(environment: environment)
                            let name = session.readPlan(for: connection.email, isCancelled: cancellation.value)
                            plan = AntigravityPlanObservation(name: name, checkedAt: Date())
                        }
                        guard !cancellation.value() else { throw CancellationError() }
                        continuation.resume(returning: AntigravitySnapshot(accountIdentity: connection.account.identity,
                            groups: output.groups, fetchedAt: fetchedAt, plan: plan))
                    } catch { continuation.resume(throwing: error) }
                }
            }
        }, onCancel: { cancellation.cancel() })
    }
}
