import SwiftUI

struct BigPlayButtonStyle: ButtonStyle {
    var diameter: CGFloat = 56
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: self.diameter * 0.4, weight: .bold))
            .foregroundStyle(.black)
            .offset(x: self.diameter * 0.03)
            .frame(width: self.diameter, height: self.diameter)
            .background(Circle().fill(PackageResourceLookup.brandAccent))
            .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
            .scaleEffect(configuration.isPressed ? 0.95 : (self.isHovering && self.isEnabled ? 1.06 : 1))
            .opacity(self.isEnabled ? 1 : 0.4)
            .animation(.spring(duration: 0.2), value: self.isHovering)
            .animation(.spring(duration: 0.15), value: configuration.isPressed)
            .onHover { self.isHovering = $0 }
            .contentShape(Circle())
    }
}
