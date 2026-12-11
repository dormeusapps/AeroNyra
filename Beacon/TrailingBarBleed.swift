//
//  TrailingBarBleed.swift
//  Beacon
//
//  Backgrounds under the vertical status bar; content stays inset.
//
//  Where the system reserves a trailing safe-area inset for its vertical
//  status bar (the closed iPhone Duo, the open one in landscape), the bar
//  stays visible and the strip is not a dead band: backgrounds and rules run
//  under it, while text, rows and every control stay left of it.
//
//  Geometry only: a screen measures its own trailing safe-area inset and
//  publishes how far a rule inset by the screen's content padding has to
//  reach to touch the edge. Where there is no trailing inset (portrait
//  iPhone) that reach is 0 and every rule draws exactly as before. Rules
//  extend by drawing past their frame (negative padding), so the layout
//  around them never moves.
//

import SwiftUI

extension EnvironmentValues {
    /// How far a rule must draw past its trailing edge to run under the
    /// screen's trailing safe-area inset; 0 when there is no such inset.
    @Entry var trailingBarBleed: CGFloat = 0
}

extension View {
    /// Measure this view's trailing safe-area inset and publish the reach for
    /// rules inside it that sit `contentPadding` in from its trailing edge.
    func measuresTrailingBar(contentPadding: CGFloat) -> some View {
        modifier(TrailingBarMeasure(contentPadding: contentPadding))
    }

    /// Draw this rule on to the screen's trailing edge, under the trailing
    /// inset; unchanged where there is none.
    func runsUnderTrailingBar() -> some View {
        modifier(TrailingBarRule())
    }
}

private struct TrailingBarMeasure: ViewModifier {
    let contentPadding: CGFloat
    @State private var inset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .environment(\.trailingBarBleed, inset > 0 ? contentPadding + inset : 0)
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.trailing } action: { new in
                if new != inset { inset = new }
            }
    }
}

private struct TrailingBarRule: ViewModifier {
    @Environment(\.trailingBarBleed) private var bleed

    func body(content: Content) -> some View {
        content.padding(.trailing, -bleed)
    }
}
