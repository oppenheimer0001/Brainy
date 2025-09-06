//
//  MessageViewModifier.swift
//  Brainy
//
//  Created by Akash Jadhav on 27/08/25.
//

import SwiftUI

struct MessageViewModifier: ViewModifier {
    
    let messageType: MessageType

    func body(content: Content) -> some View {
        if messageType == .incoming {
            content
                .padding(16)
                .background(.blue)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: 20, bottomTrailingRadius: 20))
                .padding([.vertical], 16)
        } else {
            content
                .padding([.horizontal], 16)
        }
    }
    
}

extension View {
    func messageViewModifier(_ type: MessageType) -> some View {
        return modifier(MessageViewModifier(messageType: type))
    }
}
