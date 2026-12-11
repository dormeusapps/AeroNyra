//
//  ContactBadge.swift
//  Beacon
//
//  The contact's badge in the wide sidebar and its rail (Duo canvas v2): the
//  contact's picture when one is set, otherwise the initial inside a ring in
//  the contact's identity colour, the same colour formula as the contact
//  settings avatar (`resolvedHue`, saturation 0.45, brightness 0.88).
//  Decorative: VoiceOver reads the row by its name.
//

import SwiftUI
import UIKit

struct ContactBadge: View {
    let peer: Peer
    var size: CGFloat = 42

    var body: some View {
        Group {
            if let data = peer.customAvatarData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                Circle()
                    .strokeBorder(color, lineWidth: 1.5)
                    .frame(width: size, height: size)
                    .overlay(initial)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var initial: some View {
        if let name = peer.displayName?.trimmingCharacters(in: .whitespaces),
           let first = name.first {
            Text(String(first).uppercased())
                .font(Stillwater.Serif.medium(size * 0.43))
                .foregroundStyle(color)
        } else {
            Image(systemName: "person.fill")
                .font(.system(size: size * 0.4, weight: .regular))
                .foregroundStyle(color)
        }
    }

    /// The contact's identity colour, chosen `customHue` or the key-derived hue.
    private var color: Color {
        Color(hue: peer.resolvedHue, saturation: 0.45, brightness: 0.88)
    }
}
