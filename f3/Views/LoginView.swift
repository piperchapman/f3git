import SwiftUI
import GoogleSignInSwift

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        VStack(spacing: 40) {
            Text("Login to F3 App")
                .font(.largeTitle)

            GoogleSignInButton(action: {
                authViewModel.signInWithGoogle()
            })
            .frame(width: 220, height: 48)
        }
    }
}
