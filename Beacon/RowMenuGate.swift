//
//  RowMenuGate.swift
//  Beacon
//
//  Every contact row (Home, sidebar, rail) always offers Clear History and
//  Remove Contact. Both delete rows a mounted StreamView may be reading, so
//  when the row's chat is open beside the list (it is in the stack's path),
//  the wide layout closes that chat FIRST and acts once it is out of the
//  path (the same rule ChatsRootView already follows for SAS removal).
//  Any other row acts at once.
//

import Foundation

enum RowMenuGate {

    /// True when acting on the contact `rowKey` must first close its chat:
    /// it is in the navigation path (`pathKeys`).
    static func mustCloseFirst(rowKey: Data, pathKeys: [Data]) -> Bool {
        pathKeys.contains(rowKey)
    }
}
