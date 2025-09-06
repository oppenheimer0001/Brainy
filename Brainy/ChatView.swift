//
//  ChatView.swift
//  Brainy
//
//  Created by Akash Jadhav on 27/08/25.
//

import Foundation
import FoundationModels
import SwiftUI

struct Message: Equatable {
    let content: String
    let timestamp: Date
    let type: MessageType
}

enum MessageType {
    case incoming
    case outgoing
}

struct ChatView: View {
    @State var messages: [Message]
    @State var input: String = ""
    @State var isResponding = false
    
    let session = LanguageModelSession(instructions: "You are my assistant")
    var model = SystemLanguageModel.default

    var body: some View {
        VStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(messages, id: \.timestamp) { message in
                            getMessageView(message)
                        }
                        if isResponding {
                            ProgressView()
                        }
                    }
                }
                .onChange(of: messages) {
                    if let lastMessage = messages.last {
                        withAnimation(.smooth) {
                            proxy.scrollTo(lastMessage.timestamp, anchor: .bottom)
                        }
                    }
                }
            }
            Spacer()

            getSearchBar()

        }
        .padding(16)
        .background(Color(UIColor.systemGray6))
    }
    
    @ViewBuilder
    private func getMessageView(_ message: Message) -> some View {
        HStack {
            if (message.type == .incoming) {
                Spacer()
            }

            Text(message.content)
                .messageViewModifier(message.type)

            if (message.type == .outgoing) {
                Spacer()
            }
        }
    }
    
    @ViewBuilder
    private func getSearchBar() -> some View {
        TextField("Type a message", text: $input)
            .frame(minHeight: 32)
            .padding(16)
            .glassEffect()
            .disabled(isResponding)
            .onSubmit {
                guard model.isAvailable && !isResponding else { return }

                isResponding = true;
                let requestMessage = Message(content: input, timestamp: Date(), type: .incoming)
                messages.append(requestMessage)
                generateResponse(prompt: input)
                input = ""
            }
    }
    
    private func generateResponse(prompt: String) {
        Task {
            let response: String
            do {
                response = (try await session.respond(to: prompt, options: GenerationOptions(temperature: 1.0))).content
            } catch {
                response = "Failed to generate a response. Please try again"
            }
            let responseMessage = Message(content: response, timestamp: Date(), type: .outgoing)
            messages.append(responseMessage)
            isResponding = false
        }
    }
}
