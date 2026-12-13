import SwiftUI

struct PlayerBarPlayPauseButtonStyle: ButtonStyle {
    var diameter: CGFloat = 34
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(self.colorScheme == .dark ? Color.black : Color.white)
            .frame(width: self.diameter, height: self.diameter)
            .background(Circle().fill(self.colorScheme == .dark ? Color.white : Color.black))
            .scaleEffect(configuration.isPressed ? 0.94 : (self.isHovering && self.isEnabled ? 1.06 : 1))
            .opacity(self.isEnabled ? 1 : 0.4)
            .animation(.spring(duration: 0.18), value: self.isHovering)
            .animation(.spring(duration: 0.12), value: configuration.isPressed)
            .onHover { self.isHovering = $0 }
            .contentShape(Circle())
    }
}
