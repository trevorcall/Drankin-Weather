import Foundation

/// Auth facade for preview + future Supabase anonymous / email sessions.
/// Admin gate reads `profiles.is_admin` (mock: SessionStore.preview(isAdmin: true)).
@MainActor
final class AuthService {
    enum Mode {
        case previewMock
        case supabaseAnonymous
    }

    private(set) var mode: Mode

    init() {
        mode = SupabaseConfig.isConfigured ? .supabaseAnonymous : .previewMock
    }

    /// Simulator preview uses seeded profile and skips gates.
    /// When Supabase URL/key are set in Info.plist, swap to anonymous sign-in via supabase-swift.
    func bootstrapSession(into session: SessionStore) async throws {
        guard SupabaseConfig.isConfigured else {
            mode = .previewMock
            return
        }

        mode = .supabaseAnonymous
        // supabase-swift hookup (add package dependency in Xcode when ready):
        // let client = SupabaseClient(
        //   supabaseURL: URL(string: SupabaseConfig.urlString)!,
        //   supabaseKey: SupabaseConfig.anonKey
        // )
        // try await client.auth.signInAnonymously()
        // let userId = client.auth.session?.user.id
        // load profile row; set session.profile.isAdmin from profiles.is_admin
        session.useRemoteAuth = true
    }

    func continueAnonymously(session: SessionStore) {
        session.setDisplayName(nil)
    }

    func upgradeDisplayName(_ name: String, session: SessionStore) async throws {
        session.setDisplayName(name)
        guard session.useRemoteAuth, SupabaseConfig.isConfigured else { return }
        // Future: update profiles.display_name where id = auth.uid()
    }

    func isAdmin(_ session: SessionStore) -> Bool {
        session.profile.isAdmin
    }
}
