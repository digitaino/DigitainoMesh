import Foundation
@testable import MC1
import MC1Services
import Testing

@Suite("Message signal source")
@MainActor
struct MessageSignalSourceTests {
  private func arrival(_ nodes: [UInt8], hashSize: Int = 1) -> MessagePathArrival {
    MessagePathArrival(
      id: UUID(), pathNodes: Data(nodes),
      pathLength: encodePathLen(hashSize: hashSize, hopCount: nodes.count / hashSize),
      snr: 12, rssi: nil, receivedAt: .now
    )
  }

  @Test
  func `a routed packet's signal is the last repeater's, not the first's`() {
    #expect(MessageSignalSource(arrival: arrival([0xA1, 0xB2, 0xC3])) == .repeater(Data([0xC3])))
    #expect(
      MessageSignalSource(arrival: arrival([0xA1, 0xB2, 0xC3, 0xD4], hashSize: 2)) == .repeater(Data([0xC3, 0xD4]))
    )
  }

  @Test
  func `no repeaters means the sender, and an unreadable path means unknown`() {
    #expect(MessageSignalSource(arrival: arrival([])) == .sender)
    let unreadable = MessagePathArrival(
      id: UUID(), pathNodes: Data(), pathLength: 0xFF, snr: 12, rssi: nil, receivedAt: .now
    )
    #expect(MessageSignalSource(arrival: unreadable) == .unknown)
  }

  @Test
  func `an unmatched repeater is named by its ID, never by a guess`() {
    let viewModel = MessagePathViewModel()
    #expect(viewModel.signalSourceName(.repeater(Data([0xC3])), userLocation: nil) == "C3")
    #expect(viewModel.signalSourceName(.sender, userLocation: nil) == nil)
  }

  @Test
  func `the server is named by its host, and an empty address is the default`() {
    let other = PacketScopeServer(baseURL: "https://scope.example.org/")
    #expect(other.host == "scope.example.org")
    #expect(!other.isDefault)
    #expect(PacketScopeServer(baseURL: "").isDefault)
    #expect(PacketScopeServer(baseURL: AppStorageKey.defaultPacketScopeBaseURL).isDefault)
  }
}
