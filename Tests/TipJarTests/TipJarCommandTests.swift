import Commands
import Foundation
import Testing
import TipJar
import TipJarUI

@MainActor
@Suite("TipJar Command Tests")
struct TipJarCommandTests {
  @Test("purchase command invokes the selected size")
  func purchaseCommand() async throws {
    let commander = TipJarTestCommander()

    try await PurchaseTipCommand<TipJarTestCommander>(size: .medium).perform(centre: commander)

    #expect(commander.tipJarService.state == .loaded)
    #expect(commander.store.purchasedSizes == [.medium])
  }

  /// A centre that tracks running commands refuses one that never finishes, so a purchase must
  /// finish whether it fails or succeeds.
  @Test("purchase can be repeated after failing and after succeeding")
  func purchaseCanBeRepeated() async throws {
    let commander = TipJarTestCommander()
    let command = PurchaseTipCommand<TipJarTestCommander>(size: .medium)

    commander.store.errorToThrow = TipJarStoreError.storageUnavailable
    await #expect(throws: TipJarStoreError.self) { try await commander.perform(command) }

    commander.store.errorToThrow = nil
    try await commander.perform(command)
    try await commander.perform(command)
    #expect(commander.store.purchasedSizes == [.medium, .medium])
  }

  @Test("show command asks the presenter to show the tip jar")
  func showCommand() async throws {
    let commander = TipJarTestCommander()

    try await ShowTipJarCommand<TipJarTestCommander>().perform(centre: commander)

    #expect(commander.didShowTipJar)
  }
}
