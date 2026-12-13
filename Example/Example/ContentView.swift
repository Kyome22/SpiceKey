//
//  ContentView.swift
//  Example
//
//  Created by Takuto Nakamura on 2026/12/13.
//

import SpiceKey
import SwiftUI

struct ContentView: View {
    @State var state = "Stand-by"
    @State var keyCombination: KeyCombination?
    @State var bothSideSelection: ModifierFlag?
    @State var longPressSelection: ModifierFlags?
    @State var keyComboSpiceKey: SpiceKey?
    @State var bothSideSpiceKey: SpiceKey?
    @State var longPressSpiceKey: SpiceKey?

    var body: some View {
        Form {
            LabeledContent {
                SpiceKeyField(keyCombination: $keyCombination)
                    .onChange(of: keyCombination) { _, newValue in
                        if let keyCombination = newValue {
                            keyComboSpiceKey = SpiceKey(
                                keyCombination,
                                keyDownHandler: {
                                    await MainActor.run { state = "Key Combo: Key Down" }
                                },
                                keyUpHandler: {
                                    await MainActor.run { state = "Key Combo: Key Up" }
                                }
                            )
                            keyComboSpiceKey?.register()
                            state = "Key Combo: Registered"
                        } else {
                            keyComboSpiceKey?.unregister()
                            state = "Key Combo: Unregistered"
                        }
                    }
            } label: {
                Text("Key Combo:")
            }
            Picker(selection: $bothSideSelection) {
                Text("Please select")
                    .tag(ModifierFlag?.none)
                ForEach(ModifierFlag.allCases, id: \.rawValue) { modifierFlag in
                    Text("\(modifierFlag.string) \(modifierFlag.title)")
                        .tag(ModifierFlag?.some(modifierFlag))
                }
            } label: {
                Text("Both Side:")
            }
            .onChange(of: bothSideSelection) { _, newValue in
                if let modifierFlag = newValue {
                    bothSideSpiceKey = SpiceKey(
                        modifierFlag,
                        bothModifierKeysPressHandler: {
                            await MainActor.run { state = "Both Side: Press" }
                        },
                        releaseKeyHandler: {
                            await MainActor.run { state = "Both Side: Release" }
                        }
                    )
                    bothSideSpiceKey?.register()
                    state = "Both Side: Registered"
                } else {
                    bothSideSpiceKey?.unregister()
                    state = "Both Side: Unregistered"
                }
            }
            Picker(selection: $longPressSelection) {
                Text("Please select")
                    .tag(ModifierFlags?.none)
                ForEach(Array(ModifierFlags.allCases.dropFirst()), id: \.rawValue) { modifierFlags in
                    Text("\(modifierFlags.string) \(modifierFlags.title)")
                        .tag(ModifierFlags?.some(modifierFlags))
                }
            } label: {
                Text("Long Press:")
            }
            .onChange(of: longPressSelection) { _, newValue in
                if let modifierFlags = newValue {
                    longPressSpiceKey = SpiceKey(
                        modifierFlags,
                        interval: 0.5,
                        modifierKeysLongPressHandler: {
                            await MainActor.run { state = "Long Press: Press" }
                        },
                        releaseKeyHandler: {
                            await MainActor.run { state = "Long Press: Release" }
                        }
                    )
                    longPressSpiceKey?.register()
                    state = "Long Press: Registered"
                } else {
                    longPressSpiceKey?.unregister()
                    state = "Long Press: Unregistered"
                }
            }
            Divider()
            LabeledContent {
                Text(state)
            } label: {
                Text("State:")
            }
        }
        .fixedSize()
        .padding()
    }
}
