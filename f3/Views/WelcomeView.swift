import SwiftUI
import FirebaseAuth

struct WelcomeView: View {
    let user: User
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome, \(user.displayName ?? "User")!")
                .font(.title)

            Button("Sign Out") {
                authViewModel.signOut()
            }
            .foregroundColor(.red)
        }
        .padding()
    }
}
