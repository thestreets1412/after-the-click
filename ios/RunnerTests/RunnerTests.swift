import Foundation
import Testing

struct RunnerTests {
  @Test func appProvidesCameraPurposeAndPrivacyManifest() throws {
    let app = Bundle.main
    let purpose = try #require(app.object(forInfoDictionaryKey: "NSCameraUsageDescription") as? String)
    #expect(!purpose.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    #expect(app.object(forInfoDictionaryKey: "NSPhotoLibraryUsageDescription") == nil)
    #expect(app.object(forInfoDictionaryKey: "NSLocationWhenInUseUsageDescription") == nil)

    let url = try #require(app.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
    let data = try Data(contentsOf: url)
    let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let manifest = try #require(plist as? [String: Any])
    #expect(manifest["NSPrivacyTracking"] as? Bool == false)
    let entries = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
    let reasons = entries.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
    #expect(reasons.contains("E174.1"))
    #expect(reasons.contains("CA92.1"))
  }
}
