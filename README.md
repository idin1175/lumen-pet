# Kan

Kan is a full-screen web companion. The published page is `index.html`, the authenticated server functions are in `functions/`, and the Supabase database setup is `supabase/schema.sql`.

## Camera, microphone, and face data

- After Firebase login and profile selection, the site requests camera access and starts on-device MediaPipe Face Detector and Face Landmarker processing. The new profile flow guides six head directions, but it only records that the steps were completed on this device; it does not compare faces, guess a name, or save/send camera frames, landmarks, or face features.
- Google ML Kit face detection is provided for Android and iOS. This GitHub Pages site is a browser app, so its equivalent web implementation uses MediaPipe. A native Android/iOS build would be needed to use the ML Kit SDK itself.
- The first page visit opens Firebase login. After login and explicit profile selection, the microphone is requested automatically when hands-free is enabled (enabled by default). After App Check and the server function are configured, microphone audio is sent to the OpenAI Realtime service for wake phrase detection and conversation while the page remains open. After three minutes without activity, Kan sleeps at the bottom of the screen with a soft synthetic sleep sound; a touch or a newly detected face wakes Kan. Browser camera and microphone permission prompts still require the device owner to allow access.
- Supported wake phrases are `Hey Kan`, `Hi Kan`, `헤이 칸`, and `하이칸`. The wake phrase setup now takes seven repetitions with a circular progress indicator and spoken praise. The UI includes idle blinking, listening, thinking, searching, greeting, curious, excited, surprised, worried, sad, sleepy, confused, proud, smile, wink, dazed, shiver, and dizzy eye states.

## User profiles and memory

- Log in, open **사람 정보**, and select a profile yourself to connect it to the current session. When the camera sees an unconnected face, Kan asks which profile to use or offers registration. It never decides identity from facial data.
- A profile receives an account-scoped ID such as `user_001`; up to 20 profiles can be active for one Firebase account. Profiles, preferences, explicitly requested memories, and recent conversation turns are stored in Supabase through Firebase callable functions.
- The profile screen can show stored data and delete an individual profile. **계정 삭제** removes all profiles and cascaded memory/conversation rows before deleting the Firebase account. An older version may have saved local face templates; the new version never uses them and offers a separate delete control for those old local files.

## Set up Firebase, Supabase, and voice

The Firebase web configuration is specific to a Firebase project. It cannot be looked up without access to that project. Do not paste a Supabase secret key, OpenAI key, or Google service-account credential into the website, GitHub files, or this chat. A parent, guardian, or school project owner should create the projects and manage any billing and secrets.

1. The Firebase web app configuration supplied for this site is included in `index.html`. In Firebase Console, confirm the Web app belongs to project `fine-sanctuary-0wpgt`, then enable Google and Email/Password sign-in under **Authentication → Sign-in method**. Add `idin1175.github.io` to Authentication's authorized domains if it is not already listed. The web config identifiers are public client values; do not put service-account credentials or other server secrets in the site. Restrict the Firebase API key to the deployed website where supported.
   The Firestore Database ID supplied separately is not used here; profile and conversation data continue to use the existing Supabase-backed callable functions.
2. Register the GitHub Pages hostname in Firebase Authentication's authorized domains. Set up Firebase App Check for the Web app with reCAPTCHA Enterprise and copy its site key.
3. In Supabase, create a project and run `supabase/schema.sql` in **SQL Editor**. Public browser roles have no access to the data tables; the schema enables RLS, and the server uses the Supabase secret key.
4. In Google Cloud Secret Manager, create secrets named `OPENAI_API_KEY`, `SUPABASE_URL`, and `SUPABASE_SECRET_KEY`. Grant the Firebase Functions runtime account access to those secrets. Keep the Supabase secret key on the server; it bypasses database row-level security by design.
5. Set up GitHub Actions Workload Identity Federation for this repository and grant its deployment service account permission to deploy Firebase Functions and read those Secret Manager secrets. Add the following repository **Variables** under **Settings → Secrets and variables → Actions → Variables**:
   - `FIREBASE_PROJECT_ID`: the Firebase project ID.
   - `GCP_WORKLOAD_IDENTITY_PROVIDER`: the full Google Workload Identity Provider resource name.
   - `FIREBASE_DEPLOY_SERVICE_ACCOUNT`: the deployment service-account email.
6. Open Kan and sign in on the first screen. If profile access asks for App Check, open **Firebase 연결 설정** on the account screen, enter the App Check site key, click **Firebase 연결**, then select **사람 등록 또는 선택**. After entering the home screen, triple-tap to reach the other settings. The Firebase web configuration and App Check site key are public client values; they do not replace the server secrets.
7. In GitHub, open **Actions → Deploy Kan voice functions → Run workflow**. Once it succeeds, reload Kan. Camera detection works independently; Firebase login, App Check, backend deployment, and the OpenAI secret are required for voice and Supabase memory to connect.

The functions require Firebase Authentication and App Check. Every memory operation derives the owner UID from the verified Firebase token and scopes database access to that UID. The browser never receives the Supabase secret key or permanent OpenAI key. Conversations are stored only when a profile was explicitly selected.

## GitHub Pages

Publish the repository root from the `main` branch in **Settings → Pages**. GitHub Pages serves `index.html` but cannot run server functions; the voice and Supabase features need the separate Firebase Functions workflow above.
