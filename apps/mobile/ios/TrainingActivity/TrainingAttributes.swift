import ActivityKit
import Foundation

struct TrainingAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var time: String
    }

    var name: String
}
