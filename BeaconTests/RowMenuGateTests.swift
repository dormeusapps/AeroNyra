//
//  RowMenuGateTests.swift
//  BeaconTests
//
//  Pins RowMenuGate: with no chat open beside the list (today) every row
//  keeps Clear History / Remove Contact and nothing pending is dropped; the
//  open chat's row loses them and its pending confirm is dropped; other rows
//  are untouched.
//

import XCTest
@testable import Beacon

final class RowMenuGateTests: XCTestCase {

    private let a = Data(repeating: 0xA1, count: 32)
    private let b = Data(repeating: 0xB2, count: 32)

    func testNoOpenChatAllowsEveryRow() {
        XCTAssertTrue(RowMenuGate.allowsDestructive(rowKey: a, openKey: nil))
        XCTAssertTrue(RowMenuGate.allowsDestructive(rowKey: b, openKey: nil))
    }

    func testOpenChatRowIsGated() {
        XCTAssertFalse(RowMenuGate.allowsDestructive(rowKey: a, openKey: a))
    }

    func testOtherRowsStayAllowed() {
        XCTAssertTrue(RowMenuGate.allowsDestructive(rowKey: b, openKey: a))
    }

    func testPendingForOpenChatIsDropped() {
        XCTAssertTrue(RowMenuGate.dropsPending(pendingKey: a, openKey: a))
    }

    func testPendingForOtherContactIsKept() {
        XCTAssertFalse(RowMenuGate.dropsPending(pendingKey: b, openKey: a))
    }

    func testNothingDroppedWithoutOpenChatOrPending() {
        XCTAssertFalse(RowMenuGate.dropsPending(pendingKey: a, openKey: nil))
        XCTAssertFalse(RowMenuGate.dropsPending(pendingKey: nil, openKey: a))
        XCTAssertFalse(RowMenuGate.dropsPending(pendingKey: nil, openKey: nil))
    }
}
