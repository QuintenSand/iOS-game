import SwiftUI
import SpriteKit

struct ContentView: View {
    var body: some View {
        GeometryReader { geo in
            SpriteView(scene: MenuScene(size: geo.size))
                .ignoresSafeArea()
        }
    }
}
