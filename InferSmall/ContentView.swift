import SwiftUI
import FoundationModels

#if canImport(UIKit)
import UIKit
#endif
#if canImport(AppKit)
import AppKit
#endif

struct ContentView: View {
    @State private var promptText: String = ""
    @State private var responseText: String = "Model response will appear here..."
    @State private var aiSession = LanguageModelSession()
    @State private var isGenerating: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            
            // --- Model Response Area ---
            ScrollView {
                Text(responseText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .textSelection(.enabled)
                    .foregroundColor(Color.primary)
            }
            .background(Color.clear)
            .cornerRadius(8)
            .padding([.horizontal, .top])
            .ignoresSafeArea(.keyboard, edges: .bottom)

            // --- Input and Button Area ---
            VStack {
                HStack {
                    TextField("Enter your prompt...", text: $promptText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.vertical, 8)
                        // Add the onSubmit modifier here:
                        .onSubmit {
                            // Call the action linked to the Infer button
                            if !isGenerating && !promptText.isEmpty {
                                runModelInference(prompt: promptText)
                            }
                        }
                    
                    Button(action: {
                        if !isGenerating && !promptText.isEmpty {
                            runModelInference(prompt: promptText)
                        }
                    }) {
                        Text(isGenerating ? "Wait" : "Infer")
                            .padding(.horizontal, 10)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isGenerating || promptText.isEmpty)
                    .controlSize(.large)

                    if responseText != "Model response will appear here..." && !responseText.isEmpty {
                        Button(action: {
                            copyToClipboard(text: responseText)
                        }) {
                            Image(systemName: "doc.on.clipboard")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 8)

                if isGenerating {
                    ProgressView()
                        .padding(.bottom, 8)
                }

            }
            .background(Color(.textBackgroundColor))
        }
        .padding(.top)
        .onTapGesture {
            #if os(iOS)
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            #endif
        }
    }

    // --- (Inference and Clipboard functions remain the same) ---
    func runModelInference(prompt: String) {
        isGenerating = true
        responseText = ""
        let currentPrompt = prompt

        Task {
            do {
                let session = aiSession
                let response = try await session.respond(to: currentPrompt)
                
                await MainActor.run {
                    responseText = response.content
                }
                
            } catch {
                await MainActor.run {
                    responseText = "Error: \(error.localizedDescription)"
                }
            }
            await MainActor.run {
                isGenerating = false
            }
        }
    }

    func copyToClipboard(text: String) {
        #if os(iOS) || os(tvOS)
        UIPasteboard.general.string = text
        #elseif os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        #endif
    }
}
