//
//  View+KeyboardToolbar.swift
//
//
//  Created by Praveen Kumar on 08/12/26.
//

import SwiftUI

public extension View {

  /// Hosts the view in a navigation container whose bar is hidden, so
  /// `.toolbar { ToolbarItemGroup(placement: .keyboard) { … } }` items render.
  ///
  /// In a presented sheet with no navigation container, SwiftUI drops keyboard toolbar items
  /// (observed on iOS 27, RM-59801). TarkaUI
  /// inputs (`TUISearchBar`, `TUIInputField`, `TUIEmailSubjectField`) put their **Done**
  /// button there, so a `.sheet` or `.fullScreenCover` that shows them must apply this to
  /// its content. `overlaySheet` already does.
  ///
  ///       .sheet(isPresented: $showSheet) {
  ///         SheetView()
  ///           .keyboardToolbarContainer()
  ///       }
  ///
  /// Apply it to the presented content only, never inside a view that is already in a
  /// `NavigationStack`: it would nest one stack in another.
  ///
  /// - Returns: The view inside a `NavigationStack` with the navigation bar hidden.
  func keyboardToolbarContainer() -> some View {
    NavigationStack {
      self
        .toolbar(.hidden, for: .navigationBar)
    }
  }
}
