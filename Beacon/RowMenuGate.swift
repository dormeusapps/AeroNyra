//
//  RowMenuGate.swift
//  Beacon
//
//  When the contact list sits beside an open chat (the wide sidebar), that
//  chat's row must not offer Clear History or Remove Contact: both delete
//  rows the mounted StreamView is reading (the deleted-row-under-a-mounted-
//  view hazard ChatsRootView already guards for SAS removal). A clear/remove
//  confirm already pending for a contact is dropped when that contact's chat
//  opens. `openKey` nil (today's single-column app) changes nothing.
//

import Foundation

enum RowMenuGate {

    /// True when the row for `rowKey` may offer Clear History / Remove Contact.
    static func allowsDestructive(rowKey: Data, openKey: Data?) -> Bool {
        rowKey != openKey
    }

    /// True when a confirm pending for `pendingKey` must be dropped because
    /// that contact's chat is now open.
    static func dropsPending(pendingKey: Data?, openKey: Data?) -> Bool {
        guard let pendingKey, let openKey else { return false }
        return pendingKey == openKey
    }
}
