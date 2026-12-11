//
//  RowMenuGateTests.swift
//  BeaconTests
//
//  Pins RowMenuGate: Clear History / Remove Contact on the chat open beside
//  the list close it first; with no chat open, or on any other row, they act
//  at once.
//

import XCTest
@testable import Beacon

final class RowMenuGateTests: XCTestCase {

    private let a = Data(repeating: 0xA1, count: 32)
    private let b = Data(repeating: 0xB2, count: 32)

    func testNoOpenChatActsInPlace() {
        XCTAssertFalse(RowMenuGate.mustCloseFirst(rowKey: a, pathKeys: []))
        XCTAssertFalse(RowMenuGate.mustCloseFirst(rowKey: b, pathKeys: []))
    }

    func testOpenChatClosesFirst() {
        XCTAssertTrue(RowMenuGate.mustCloseFirst(rowKey: a, pathKeys: [a]))
    }

    func testOtherRowActsInPlace() {
        XCTAssertFalse(RowMenuGate.mustCloseFirst(rowKey: b, pathKeys: [a]))
    }
}
