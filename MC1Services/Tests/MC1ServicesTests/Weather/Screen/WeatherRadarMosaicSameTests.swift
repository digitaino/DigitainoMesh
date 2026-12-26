import CryptoKit
import Foundation
@testable import MC1Services
import MeshWX
import Testing

/// Pictures of 2 to 16 degrees are drawn the same to the last bit, whatever else the merge learns
/// (docs/MESHWX_UI.md §18.2). A constant that changes means those pictures look different.
@Suite("Weather radar mosaic, unchanged for 2 degrees and up")
struct WeatherRadarMosaicSameTests {
  typealias M = WeatherRadarMosaicTests

  /// The stacks, one to a seed from 1.
  static func stack(_ seed: UInt64) -> [WeatherStoredRadarTile] {
    var random = SeededRandom(seed: seed)
    return M.randomTiles(20, using: &random, zooms: 0...3)
  }

  static func digest(_ words: [String]) -> String {
    SHA256.hash(data: Data(words.joined(separator: "\n").utf8)).map { String(format: "%02x", $0) }.joined()
  }

  static func bits(_ box: WeatherRadarRectangle) -> String {
    [box.south, box.west, box.north, box.east].map { String($0.bitPattern, radix: 16) }.joined(separator: " ")
  }

  @Test
  func `the blocks are the same to the last bit`() {
    let found = (1...UInt64(40)).map { seed in
      Self.digest(M.mosaic(Self.stack(seed)).blocks.map { "\($0.kind) \($0.isFaint) \(Self.bits($0.box))" })
    }
    #expect(found == Self.blocks)
  }

  @Test
  func `the picture at a point and the cells in a box are the same to the last bit`() {
    let found = Self.digest((1...UInt64(40)).flatMap { seed -> [String] in
      let mosaic = M.mosaic(Self.stack(seed))
      let box = WeatherRadarRectangle(level: .none, south: 28.4, west: -99.3, north: 31.7, east: -95.6)
      let cells = mosaic.cells(in: box).map { cell in
        "\(cell.level) \(Self.bits(cell.box)) \(cell.middle.latitude.bitPattern) \(cell.middle.longitude.bitPattern)"
          + " \(cell.place.picture) \(cell.place.row) \(cell.place.column)"
      }
      let points = stride(from: 26.0, through: 34, by: 0.13).flatMap { latitude in
        stride(from: -102.0, through: -93, by: 0.17).map { longitude in
          let point = MeshWXCoordinate(latitude: latitude, longitude: longitude)
          let place = mosaic.place(at: point)
          return "\(mosaic.index(at: point) ?? -1) \(place?.row ?? -1) \(place?.column ?? -1)"
        }
      }
      return cells + points
    })
    #expect(found == Self.reading)
  }

  static let reading = "f722f391b1555c3726591100476edc94dc0f2b32414f62943759135a9761e457"

  static let blocks: [String] = [
    "6de30e227154340c76c2e3136ff791b1c4a91c0e3145ab305b33b0a3851ebf24",
    "cdf649c7cc377024df0c90e88a5c55a56466aa0dd3bfeea0154953ecefa2370e",
    "0afcd794b551286611d471a25f4e7e67ca9b4e2c57017f658bd4a702cbfeda8d",
    "5b19fdeef7b24bbbd01b99214495521ae1ced700dbd21beb468d88a07b11e62a",
    "aef353e1d2155c4f4b23db316a887a039d7c0a946c619f6c60f2b4955fabbf3a",
    "f83e5ce82b549d6d8cff0cc8dc452b29d6998fde74e3580e499ed4610d123877",
    "520020feb6f9c0a51339d50fed1f3171bd6187e5d149ebe7d8f577a33a89333f",
    "f2f8795c2030d7c8c51745f2afdf553f4305aea817bf8a04b04170aec720df0d",
    "adc8d2d29d8745b61f769a76d5d0927dbb881aa953fb6f018430f7579dd776f7",
    "31650eef7f1b937ba9d8bf30172f7111996e81804cb0193c238583d6d4d34956",
    "f2d4eee46971d32f2d02163badc4f7dc892bf6f543de3d66e31a6a8b02efc7b2",
    "578aa2c885bb73d3d1d876d0918a9a5e7165c688722dffaa683cdbe485aca1f4",
    "32669ed4f16c3804e17f23550fc156272b69c6777e9717d20b257b247e92925c",
    "8e384caa3a05f63ab6c8245f6ca8fa9c9e719716b548c0817eb64623b60c5480",
    "4cbf8723f66943e43568eb158b3d368ac0ea2f35883f0c22094ab76d0fb05fd0",
    "fe3e9793d04db9a9bc5a47f3442c1cc25f4a18e3f4db3c135c396da5b8b40063",
    "27a75e12fe08b9314936f3be0591998fcaa91abf90bd9df41634d4f53a28c18f",
    "5f50e0829c474f715ebfe3362989dd063d9c67cbea51232669d4164f4e712b75",
    "75ae325ce1f8e41637dde0fd4728ae7be260da85c520353ae7afd4333158e584",
    "792af983ded700172f9b68c1556e468b976829463bd4cefe65dbc94ef6deab67",
    "3800f506a202131327be4577572a411185858b7c586dcbbb6d8f274896d383ba",
    "cb82b5c994e155495dd1036a293421794feec4c328a6b21b5a5a698acd75ce4a",
    "8555881fbf1723b7fa19366b58b108448ab94ccc1d763e02cd6c593b5a722835",
    "7ad9dadc086c4296eb300c9af1f5e05cdba7a0b4297046631b36f03cf893c6e5",
    "c9648bf49fde4ce8a40aab5f4f8f77a7234c492d88daf4e315273c3bb3d2a58e",
    "ff97f6d70bdc717dbba51b651e335db2f0f929ae09cfbadaa4b89d8a4ee27603",
    "8ba3d8b38aa0ca2958c5f748c23015bb958f303a23567fe4dc51b4621db7fba3",
    "c75f5655a4af60c02feba8a68c579bd27cb7978422682e2470857f9ead7929a2",
    "5378a0d7e0b7c1e3e9f6550a06335d4b3807159d7e5908895ee70ed2e758578b",
    "4840865b15985ddcf06bfbd1c845e96af79b85da6e87a06ff674ff7272cdae3f",
    "f45adc78d02feaea8f2a0727530eb7ffb2a07d70c45ff40d681c3d01fa6c6695",
    "6846e1ec0e38da9bbbaeb5cff7f9a21788c0fb109e16b22c98481eefd0a5b1b0",
    "3faf070b226c35b0f4989c732e81bbc3282048078b3bf12ba6b3065aa2b5c5c9",
    "d5b2afff412492e419e6cf855f3a235018152fd1a5952721672de32d2bda9f9d",
    "5d8723856bcf2193ed3f886f1c89c187dfee6e9522f6c5a0c23356de73a838b8",
    "463c41149882e309f7882a703381715c76f038446a6491d5130149de1b259a9d",
    "c0c6359d82b9330f2025cc98447e20c4ce3cd15ff635854c8e333113b6c4dde4",
    "f212b4f557a329a2ba1acd2cb559a4ee20ee8b2f13627da38d2b671e953f978f",
    "f746233541ac31ccc806af9e67ce8a044865fb1ea8d617a497776aae4984c959",
    "58efc368bc594f933cff18825a8285388d9de00d5d0b7ab74a35d361b234f6ff",
  ]
}
