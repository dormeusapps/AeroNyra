//
//  ChatVisibilityTests.swift
//  BeaconTests
//
//  Pins ChatVisibility: a pure move of StreamView's `visibleMessages`
//  filter (same rows, same order), one case per rule, and the sidebar
//  preview's fallbacks (newest shown message, nil when none is shown).
//

import XCTest
@testable import Beacon

@MainActor
final class ChatVisibilityTests: XCTestCase {

    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func message(_ text: String, outbound: Bool = false, at seconds: TimeInterval = 0) -> Message {
        Message(content: text, isOutbound: outbound, timestamp: t0.addingTimeInterval(seconds))
    }

    private func shown(_ m: Message, reported: String = "", enabled: Bool = true, words: String = "") -> Bool {
        ChatVisibility.isVisible(m, reportedIDs: reported, filterEnabled: enabled, filterWords: words)
    }

    // MARK: - Pure move

    /// The filter StreamView carried inline (Conversation1View.swift:182-189
    /// at 60e99ea), copied verbatim; ChatVisibility.visible must match it.
    private func todaysInlineFilter(_ sortedMessages: [Message], reportedMessageIDs: String,
                                    contentFilterEnabled: Bool, contentFilterWords: String) -> [Message] {
        sortedMessages.filter {
            !ReportedMessages.contains($0.id, in: reportedMessageIDs)
                && !ContentFilter.hidesStoredText($0.content, isOutbound: $0.isOutbound,
                                                  enabled: contentFilterEnabled,
                                                  userWords: contentFilterWords)
        }
    }

    func testVisibleMatchesTodaysInlineFilter() {
        let reported = message("see you at 7", at: 1)
        let rows = [
            message("hello", at: 0),
            reported,
            message("you bitch", at: 2),
            message("you bitch", outbound: true, at: 3),
            message("pineapple", at: 4),
            message("", at: 5),
            message("night", outbound: true, at: 6),
        ]
        let reportedRaw = ReportedMessages.adding(reported.id, to: "")
        for enabled in [true, false] {
            for words in ["", "pineapple"] {
                for raw in ["", reportedRaw] {
                    let expected = todaysInlineFilter(rows, reportedMessageIDs: raw,
                                                      contentFilterEnabled: enabled, contentFilterWords: words)
                    let actual = ChatVisibility.visible(rows, reportedIDs: raw,
                                                        filterEnabled: enabled, filterWords: words)
                    XCTAssertEqual(actual.map(\.id), expected.map(\.id),
                                   "enabled=\(enabled) words=\(words) reported=\(!raw.isEmpty)")
                }
            }
        }
    }

    // MARK: - One case per rule

    func testReportedIsHidden() {
        let m = message("see you at 7")
        XCTAssertFalse(shown(m, reported: ReportedMessages.adding(m.id, to: "")))
        XCTAssertFalse(shown(m, reported: ReportedMessages.adding(m.id, to: UUID().uuidString)))
    }

    func testReportedOutboundIsHidden() {
        let m = message("see you at 7", outbound: true)
        XCTAssertFalse(shown(m, reported: ReportedMessages.adding(m.id, to: "")))
    }

    func testFilterOnInboundMatchIsHidden() {
        XCTAssertFalse(shown(message("you bitch")))
    }

    func testFilterOnUserWordIsHidden() {
        XCTAssertFalse(shown(message("pineapple"), words: "pineapple"))
    }

    func testFilterOffShowsMatch() {
        XCTAssertTrue(shown(message("you bitch"), enabled: false))
    }

    func testOutboundMatchIsShown() {
        XCTAssertTrue(shown(message("you bitch", outbound: true)))
    }

    func testEmptyContentIsShown() {
        XCTAssertTrue(shown(message("")))
    }

    func testNoMatchIsShown() {
        XCTAssertTrue(shown(message("see you at 7")))
    }

    // MARK: - Preview fallbacks

    private func latest(_ rows: [Message], reported: String = "", enabled: Bool = true) -> Message? {
        ChatVisibility.latestVisible(rows, reportedIDs: reported, filterEnabled: enabled, filterWords: "")
    }

    func testPreviewIsNewestShownMessageRegardlessOfInputOrder() {
        let older = message("first", at: 0)
        let newer = message("second", at: 10)
        XCTAssertEqual(latest([newer, older])?.id, newer.id)
        XCTAssertEqual(latest([older, newer])?.id, newer.id)
    }

    func testPreviewFallsBackWhenNewestIsReported() {
        let older = message("first", at: 0)
        let newer = message("second", at: 10)
        XCTAssertEqual(latest([older, newer], reported: ReportedMessages.adding(newer.id, to: ""))?.id, older.id)
    }

    func testPreviewFallsBackWhenNewestIsFiltered() {
        let older = message("first", at: 0)
        let newer = message("you bitch", at: 10)
        XCTAssertEqual(latest([older, newer])?.id, older.id)
        XCTAssertEqual(latest([older, newer], enabled: false)?.id, newer.id)
    }

    func testPreviewIsNilWhenAllHidden() {
        let a = message("you bitch", at: 0)
        let b = message("see you", at: 10)
        XCTAssertNil(latest([a, b], reported: ReportedMessages.adding(b.id, to: "")))
    }

    func testPreviewIsNilWhenEmpty() {
        XCTAssertNil(latest([]))
    }
}
