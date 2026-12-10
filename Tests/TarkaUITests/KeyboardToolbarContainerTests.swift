@testable import TarkaUI
import SwiftUI
import XCTest

/// `.toolbar { ToolbarItemGroup(placement: .keyboard) }` only renders inside a navigation
/// container. TUISearchBar, TUIInputField and TUIEmailSubjectField put their Done button there,
/// so every presentation that shows them must provide one (RM-59801).
@MainActor
final class KeyboardToolbarContainerTests: XCTestCase {

  private var window: UIWindow?

  override func tearDown() {
    window?.isHidden = true
    window = nil
    super.tearDown()
  }

  /// The overlay sheet was a bare `.sheet`, so text inputs inside it lost their keyboard Done.
  func testOverlaySheetHostsContentInANavigationContainerWithItsBarHidden() throws {
    let destination = OverlaySheet<Text>.DestinationView(
      isPresented: .constant(true),
      contentView: { Text("Sheet") })

    let navigation = try XCTUnwrap(
      hostedNavigationController(for: destination),
      "Overlay sheet content has no navigation container, so `.keyboard` toolbar items are dropped")
    XCTAssertTrue(navigation.isNavigationBarHidden, "The container must not add a visible navigation bar")
  }

  func testKeyboardToolbarContainerAddsANavigationContainerWithItsBarHidden() throws {
    let navigation = try XCTUnwrap(hostedNavigationController(for: Text("Content").keyboardToolbarContainer()))
    XCTAssertTrue(navigation.isNavigationBarHidden)
  }

  /// Negative control: a plain view has no navigation container, which is why the
  /// keyboard Done button disappeared in the first place.
  func testPlainContentHasNoNavigationContainer() {
    XCTAssertNil(hostedNavigationController(for: Text("Content")))
  }

  // MARK: - Helpers

  /// Structural guard: `NavigationStack` is backed by a `UINavigationController` on iOS. Hosts
  /// the view in a window and polls (bounded) until SwiftUI has built the controller tree.
  private func hostedNavigationController(
    for view: some View,
    timeout: TimeInterval = 2) -> UINavigationController? {
    let host = UIHostingController(rootView: view)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    window.rootViewController = host
    window.makeKeyAndVisible()
    self.window = window

    let deadline = Date().addingTimeInterval(timeout)
    repeat {
      host.view.layoutIfNeeded()
      if let navigation = host.firstDescendant(of: UINavigationController.self) {
        return navigation
      }
      RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    } while Date() < deadline
    return nil
  }
}

private extension UIViewController {
  func firstDescendant<T: UIViewController>(of type: T.Type) -> T? {
    for child in children {
      if let match = child as? T ?? child.firstDescendant(of: type) {
        return match
      }
    }
    return nil
  }
}
