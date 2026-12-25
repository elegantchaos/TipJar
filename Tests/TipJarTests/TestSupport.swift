import Commands
import Foundation
@testable import TipJar
@testable import TipJarUI
@testable import TipJarUbiquitousStore

final class FakeUbiquitousStore: UbiquitousKeyValueStoring {
  private var storage: [String: Data] = [:]

  func data(forKey key: String) -> Data? {
    storage[key]
  }

  func set(_ value: Data?, forKey key: String) {
    storage[key] = value
  }

  func synchronize() -> Bool {
    true
  }
}

@MainActor
final class TipJarTestCommander: CommandCentre, TipJarServiceProvider, TipJarPresenter {
  let store = MockTipJarStore()
  let tipJarService: TipJarService
  private(set) var didShowTipJar = false

  /// The identifiers of the commands that have started and not finished.
  private var running: Set<String> = []

  init() {
    tipJarService = TipJarService(
      configuration: TipJarConfiguration(productPrefix: "com.elegantchaos.actionstatus"),
      purchaseHistory: InMemoryTipJarPurchaseHistory(),
      store: store
    )
  }

  func showTipJar() {
    didShowTipJar = true
  }

  /// Marks the command as running, as an application's centre does.
  func recordStartedCommand<C: Command>(_ command: C) where C.Centre == TipJarTestCommander {
    running.insert(command.id)
  }

  /// Marks the command as finished, whatever its outcome.
  func recordFinishedCommand<C: Command>(_ command: C, outcome: CommandOutcome)
  where C.Centre == TipJarTestCommander {
    running.remove(command.id)
  }

  /// Whether the command has started and not finished.
  func isRunning<C: Command>(_ command: C) -> Bool where C.Centre == TipJarTestCommander {
    running.contains(command.id)
  }
}
