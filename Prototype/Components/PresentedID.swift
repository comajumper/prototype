//
//  PresenterID.swift
//  Prototype
//
//  Created by Dima Bykov on 26/04/2026.
//
//  A protocol with a single requirement: the type has an id property.
//  SwiftUI uses id to track which item is being presented, so it knows when to show, hide, or replace a sheet.
//

import Foundation

struct PresentedID: Identifiable {
    let id: String
}
