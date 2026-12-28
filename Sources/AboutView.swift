import SwiftUI

struct AboutView: View {
    private let developerURL = URL(string: "https://www.tertiaryinfotech.com")!
    private let privacyURL = URL(string: "https://www.tertiaryinfotech.com/privacy")!
    private let termsURL = URL(string: "https://www.tertiaryinfotech.com/terms")!

    private var versionString: String {
        let i = Bundle.main.infoDictionary
        let s = i?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = i?["CFBundleVersion"] as? String ?? "1"
        return "\(s) (\(b))"
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("About")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.ink)

                    // App card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            Image(systemName: "circle.hexagongrid.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(Theme.highlight)
                            Text("LahLah Spin")
                                .font(.title3.bold())
                                .foregroundStyle(Theme.ink)
                        }
                        Text("A colorful fortune wheel for making fun, random decisions. Add up to 20 choices, press the button in the middle of the wheel, and let it pick a winner — with the click of a real prize wheel, celebration music, and balloons. After a spin you can remove the winner so the next spin picks someone else.")
                            .foregroundStyle(Theme.mutedInk)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard(padding: 18)

                    // Developer card
                    Text("DEVELOPER")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.mutedInk)
                    VStack(alignment: .leading, spacing: 0) {
                        Label("Tertiary Infotech Academy Pte Ltd", systemImage: "building.2.fill")
                            .foregroundStyle(Theme.ink)
                            .padding(.vertical, 14)
                        Divider().overlay(Theme.cardStroke)
                        Link(destination: developerURL) {
                            Label("tertiaryinfotech.com", systemImage: "globe")
                                .foregroundStyle(Theme.highlight)
                        }
                        .padding(.vertical, 14)
                        Divider().overlay(Theme.cardStroke)
                        Link(destination: privacyURL) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(Theme.highlight)
                        }
                        .padding(.vertical, 14)
                        Divider().overlay(Theme.cardStroke)
                        Link(destination: termsURL) {
                            Label("Terms of Use", systemImage: "doc.text.fill")
                                .foregroundStyle(Theme.highlight)
                        }
                        .padding(.vertical, 14)
                    }
                    .padding(.horizontal, 16)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.cardStroke, lineWidth: 1))

                    // Version row
                    HStack {
                        Text("Version").foregroundStyle(Theme.ink)
                        Spacer()
                        Text(versionString).foregroundStyle(Theme.mutedInk)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.cardStroke, lineWidth: 1))
                }
                .padding(22)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
