//
//  ContentView.swift
//  AnimateAIDemoApp
//
//  Created by Muhammad Bilal on 13/05/2026.
//

import SwiftUI
import AnimateAI

struct ContentView: View {
    
    @State private var customPrompt: String = ""
    @State private var isLoading: Bool = false
    
    // Preset demo prompts
    let presets: [(emoji: String, title: String, prompt: String)] = [
        ("🎉", "Purchase Complete", "User just completed their first purchase in the app"),
        ("✅", "Goal Achieved", "User achieved their daily fitness goal"),
        ("❌", "Payment Failed", "Payment method was declined"),
        ("🚀", "Welcome!", "Brand new user opening the app for the first time"),
        ("⭐", "Level Up", "User just leveled up in a game"),
        ("💔", "Subscription Cancelled", "User cancelled their subscription"),
        ("🎓", "Course Complete", "User finished an entire learning course"),
        ("🔥", "Streak!", "User maintained a 7 day streak"),
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // Header
                        VStack(spacing: 8) {
                            Text("✨ AnimateAI")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                            Text("One line of code. Beautiful animations.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.top, 20)
                        
                        // Code snippet
                        VStack(alignment: .leading, spacing: 8) {
                            Text("HOW IT WORKS")
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.horizontal)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("// Add to any iOS app")
                                    .foregroundColor(.green.opacity(0.7))
                                Text("import AnimateAI")
                                    .foregroundColor(.purple.opacity(0.9))
                                Text("")
                                Text("AnimateAI.show(")
                                    .foregroundColor(.white)
                                HStack(spacing: 0) {
                                    Text("    prompt: ")
                                        .foregroundColor(.white)
                                    Text("\"celebrate a win\"")
                                        .foregroundColor(.orange)
                                }
                                Text(")")
                                    .foregroundColor(.white)
                            }
                            .font(.system(.body, design: .monospaced))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.black.opacity(0.4))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        
                        // Preset buttons
                        VStack(alignment: .leading, spacing: 12) {
                            Text("TAP ANY SCENARIO")
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(presets, id: \.title) { preset in
                                    PresetButton(
                                        emoji: preset.emoji,
                                        title: preset.title,
                                        isLoading: isLoading
                                    ) {
                                        triggerAnimation(prompt: preset.prompt)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Custom prompt
                        VStack(alignment: .leading, spacing: 12) {
                            Text("OR WRITE YOUR OWN")
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.4))
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                TextField("Describe any moment...", text: $customPrompt)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.white.opacity(0.07))
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                                    )
                                
                                Button(action: {
                                    guard !customPrompt.isEmpty else { return }
                                    triggerAnimation(prompt: customPrompt)
                                }) {
                                    HStack {
                                        if isLoading {
                                            ProgressView().tint(.white)
                                            Text("Claude is thinking...")
                                        } else {
                                            Image(systemName: "sparkles")
                                            Text("Generate Animation")
                                                .fontWeight(.semibold)
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        LinearGradient(
                                            colors: customPrompt.isEmpty ?
                                                [Color.gray.opacity(0.3), Color.gray.opacity(0.3)] :
                                                [Color(hex: "7F00FF"), Color(hex: "E100FF")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(16)
                                }
                                .disabled(customPrompt.isEmpty || isLoading)
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            // Configure SDK with API key
            AnimateAI.configure(apiKey: Secrets.anthropicAPIKey)
        }
    }
    
    func triggerAnimation(prompt: String) {
        isLoading = true
        Task {
            await AnimateAI.show(prompt: prompt)
            await MainActor.run {
                isLoading = false
            }
        }
    }
}

// Preset button component
struct PresetButton: View {
    let emoji: String
    let title: String
    let isLoading: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 32))
                Text(title)
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white.opacity(0.07))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.6 : 1)
    }
}

// Hex color extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
}
