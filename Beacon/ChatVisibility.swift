//
//  ChatVisibility.swift
//  Beacon
//
//  The one rule for which stored messages a chat shows: every row except
//  reported ones and, while the content filter is ON, except received texts
//  with a filtered word stored before the inbox's drop existed. Moved
//  unchanged out of StreamView's `visibleMessages` so the chat and the
//  contact sidebar's preview line read the same rule. PRESENTATION ONLY:
//  nothing here mutates or deletes a row (see ReportedMessages, ContentFilter).
//

import Foundation

@MainActor
enum ChatVisibility {

    /// True when the chat shows `message`. `reportedIDs`, `filterEnabled` and
    /// `filterWords` are the stored values of `aeronyra.reportedMessages.v1`,
    /// `ContentFilter.enabledKey` and `ContentFilter.wordsKey`.
    static func isVisible(_ message: Message, reportedIDs: String,
                          filterEnabled: Bool, filterWords: String) -> Bool {
        !ReportedMessages.contains(message.id, in: reportedIDs)
            && !ContentFilter.hidesStoredText(message.content, isOutbound: message.isOutbound,
                                              enabled: filterEnabled,
                                              userWords: filterWords)
    }

    /// `messages` with the hidden rows left out, order kept.
    static func visible(_ messages: [Message], reportedIDs: String,
                        filterEnabled: Bool, filterWords: String) -> [Message] {
        messages.filter {
            isVisible($0, reportedIDs: reportedIDs,
                      filterEnabled: filterEnabled, filterWords: filterWords)
        }
    }

    /// The newest message the chat shows (by timestamp), or nil when none is
    /// shown: the sidebar's preview line.
    static func latestVisible(_ messages: [Message], reportedIDs: String,
                              filterEnabled: Bool, filterWords: String) -> Message? {
        messages.sorted { $0.timestamp < $1.timestamp }.last {
            isVisible($0, reportedIDs: reportedIDs,
                      filterEnabled: filterEnabled, filterWords: filterWords)
        }
    }
}
