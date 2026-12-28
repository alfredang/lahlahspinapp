import SwiftUI

struct FeedbackView: View {
    private let whatsAppNumber = "6588666375"   // +65 8866 6375, no "+"/spaces
    @State private var title = ""
    @State private var message = ""

    private var canSend: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Feedback")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)
                    Text("Love it, found a bug, or have an idea? Send us a message.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.mutedInk)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("TITLE").font(.caption.weight(.semibold)).foregroundStyle(Theme.mutedInk)
                        TextField("", text: $title,
                                  prompt: Text("Subject").foregroundColor(Theme.mutedInk))
                            .foregroundStyle(Theme.ink)
                            .padding(.vertical, 12).padding(.horizontal, 14)
                            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardStroke, lineWidth: 1))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("MESSAGE").font(.caption.weight(.semibold)).foregroundStyle(Theme.mutedInk)
                        ZStack(alignment: .topLeading) {
                            if message.isEmpty {
                                Text("Your message…")
                                    .foregroundStyle(Theme.mutedInk)
                                    .padding(.top, 8).padding(.leading, 5)
                            }
                            TextEditor(text: $message)
                                .foregroundStyle(Theme.ink)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 160)
                        }
                        .padding(.vertical, 6).padding(.horizontal, 8)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardStroke, lineWidth: 1))
                    }

                    Button(action: send) {
                        Label("Send via WhatsApp", systemImage: "paperplane.fill")
                            .font(.headline)
                            .foregroundStyle(Theme.onEmber)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Theme.ember, in: Capsule())
                    }
                    .disabled(!canSend)
                    .opacity(canSend ? 1 : 0.5)
                }
                .padding(22)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func send() {
        var body = ""
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let m = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { body += "*\(t)*\n" }
        body += m
        var comps = URLComponents()
        comps.scheme = "https"; comps.host = "wa.me"; comps.path = "/\(whatsAppNumber)"
        comps.queryItems = [URLQueryItem(name: "text", value: body)]
        if let url = comps.url { UIApplication.shared.open(url) }
    }
}
