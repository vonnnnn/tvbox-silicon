#if os(iOS)
import ActivityKit
import SwiftUI
import WidgetKit

/// The playback Live Activity (Dynamic Island and Lock Screen): what is playing, and a tap
/// anywhere on it opens the app (`yingxia://open`, which no link handler claims, so it only
/// brings Yingxia to the front). The system Now Playing island does not return to the app
/// in the sideloaded build, so the app shows its own. Started and ended by
/// `LiveActivityManager` in the app; drawn by `PlaybackLiveActivity` in the widget extension.
/// This file is compiled into the macOS app and extension too, hence the iOS guard.
struct PlaybackActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable, Sendable {
        var title: String
        var subtitle: String
        var isPlaying: Bool
        var isVideo: Bool
    }
}

extension PlaybackActivityAttributes.ContentState {
    var symbol: String { isVideo ? "play.tv.fill" : "music.note" }
    var playSymbol: String { isPlaying ? "pause.fill" : "play.fill" }
}

/// The Lock Screen and banner presentation.
struct PlaybackActivityLockScreenView: View {
    let state: PlaybackActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: state.symbol)
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(state.title).font(.headline).lineLimit(1)
                if !state.subtitle.isEmpty {
                    Text(state.subtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer()
            Image(systemName: state.playSymbol)
                .font(.title3)
        }
        .padding()
        .widgetURL(URL(string: "yingxia://open"))
    }
}

/// The Dynamic Island presentations: expanded, compact and minimal.
enum PlaybackActivityIsland {
    static func island(state: PlaybackActivityAttributes.ContentState) -> DynamicIsland {
        DynamicIsland {
            DynamicIslandExpandedRegion(.leading) {
                Image(systemName: state.symbol).font(.title3)
            }
            DynamicIslandExpandedRegion(.center) {
                Text(state.title).font(.headline).lineLimit(1)
            }
            DynamicIslandExpandedRegion(.trailing) {
                Image(systemName: state.playSymbol).font(.title3)
            }
            DynamicIslandExpandedRegion(.bottom) {
                if !state.subtitle.isEmpty {
                    Text(state.subtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                }
            }
        } compactLeading: {
            Image(systemName: state.symbol)
        } compactTrailing: {
            Image(systemName: state.playSymbol)
        } minimal: {
            Image(systemName: state.symbol)
        }
        .widgetURL(URL(string: "yingxia://open"))
    }
}
#endif
