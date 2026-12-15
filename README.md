# Drankin Weather

Saturday crew challenges — opt in Thursday, lock Friday night, close the rings on Saturday, earn your beers.

Native **SwiftUI** iPhone app (iOS 17+). The Simulator preview boots **straight onto the main Board** with seeded mock data so you can judge the feel immediately.

## Open in Xcode (Simulator preview)

1. Clone: `https://github.com/trevorcall/Drankin-Weather.git`
2. Open **`DrankinWeather.xcodeproj`** (not a random folder file).
3. Scheme should be **DrankinWeather** → destination an **iPhone** simulator.
4. Signing: select your **Personal Team** under the DrankinWeather target if prompted.
5. **Product → Clean Build Folder**, then **Run** (⌘K / ⌘R).

You should land on the **Board** tab: live challenge, completion rings, live pulse. Also tap **Chat**, **Profile**, **Archive**, and **Admin**.

If the build fails, copy the top red error from the Issue navigator (⌘5) and send it over.

### Try in preview

- Tap a ring or **+** to log a contribution (smart default amount).
- Log enough to **close a ring** and see the celebration + local notification prompt.
- **Admin → Lock now / Mark live / Publish recruiting** to walk the weekly lifecycle.
- **Profile** to claim a username, set age (under 21 blocks beer goals), edit a log within 30 minutes.

No Supabase project is required for this rough draft.

## Architecture (preview)

| Layer | What you get |
|--------|----------------|
| UI | Board, Chat, Profile, Archive, Admin |
| Data | `MockChallengeStore` seeded mid-Saturday |
| Auth | Preview session as admin “Trevor”; anonymous/username upgrade on Profile |
| Notifications | `UNUserNotificationCenter` local alerts on lock / ring close / all-clear |
| Backend ready | `supabase/migrations` + Info.plist `SUPABASE_*` placeholders |

### Weekly lifecycle

`draft` → `recruiting` (Thu announce / opt-in) → `locked` (Fri night) → `live` (Sat) → `complete` (all rings closed)

Targets = **per-person × opt-ins** until lock, then frozen.

## Supabase (later)

1. Create a Supabase project.
2. Enable **Anonymous sign-ins**.
3. Put the URL and anon key into `DrankinWeather/Resources/Info.plist` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
4. Apply migrations:

```bash
supabase link --project-ref <your-ref>
supabase db push
```

5. Mark yourself admin:

```sql
update public.profiles set is_admin = true where id = '<your-auth-user-uuid>';
```

6. Add the **supabase-swift** package in Xcode and finish wiring in `AuthService` / repository (stubs are in `Services/`).

Schema includes: profiles, challenges, challenge_goals, challenge_opt_ins, contributions (30-min edit window), goal_completions, chat_messages, `lock_challenge` RPC, RLS, realtime publication.

## Design notes

Playful polish, not sterile corporate — completion rings as the main gamification (closure drive), per-ring + all-clear celebrations, no points/badge theater in v1.

## License

MIT
