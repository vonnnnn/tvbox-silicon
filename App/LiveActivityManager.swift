#if os(iOS)
import ActivityKit
import Foundation

/// The playback Live Activity's life in the app: music (`MusicRemoteControl`) and video
/// (`VideoNowPlaying`) report what is playing beside their Now Playing writes, and whichever
/// reported last owns the one activity. A tap on the island or the Lock Screen banner opens
/// the app (Widgets/Shared/PlaybackLiveActivity.swift); the system Now Playing island does
/// not return to the app in the sideloaded build.
@MainActor final class LiveActivityManager {
    static let shared = LiveActivityManager()

    enum Owner { case music, video }

    private var activity: Activity<PlaybackActivityAttributes>?
    private var owner: Owner?
    private var shown: PlaybackActivityAttributes.ContentState?

    private init() {}

    /// Shows or updates the activity. Callers report on every Now Playing write; nothing is
    /// sent to the system until the title, subtitle or playing state actually changes.
    func show(owner: Owner, title: String, subtitle: String, isPlaying: Bool, isVideo: Bool) {
        // Disabled: with a matching provisioning profile the system Now Playing
        // island returns to the app, so the own Live Activity is not needed.
        return
        guard !title.isEmpty else { return }
        let state = PlaybackActivityAttributes.ContentState(title: title, subtitle: subtitle,
                                                             isPlaying: isPlaying, isVideo: isVideo)
        if owner == self.owner, state == shown, activity != nil { return }
        self.owner = owner
        shown = state
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        // An activity from a previous launch (the app was killed while playing) is adopted
        // rather than duplicated; any others are ended.
        if activity == nil {
            let existing = Activity<PlaybackActivityAttributes>.activities
            activity = existing.first
            for stale in existing.dropFirst() { end(stale) }
        }
        let content = ActivityContent(state: state, staleDate: nil)
        if let activity {
            // Activity is not Sendable in this SDK; the manager is @MainActor and this is
            // the only reference sent out, so the update cannot race another access.
            nonisolated(unsafe) let activity = activity
            Task { await activity.update(content) }
        } else {
            activity = try? Activity.request(attributes: PlaybackActivityAttributes(), content: content, pushType: nil)
        }
    }

    /// Ends the activity, but only for the owner that showed it: music giving up Now Playing
    /// to a video must not end the video's activity, or the other way round.
    func hide(owner: Owner) {
        guard owner == self.owner else { return }
        self.owner = nil
        shown = nil
        if let activity { end(activity) }
        activity = nil
    }

    private func end(_ activity: Activity<PlaybackActivityAttributes>) {
        nonisolated(unsafe) let activity = activity
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
}
#endif
