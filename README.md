# Kan

Kan is a full-screen web companion. The published page is `index.html`, the authenticated server functions are in `functions/`, and the Supabase database setup is `supabase/schema.sql`.

## Camera, microphone, and face data

- On page entry, the site requests camera access and starts on-device MediaPipe Face Detector and Face Landmarker processing. It detects whether a face is present and reads short-lived expression cues for the eyes. It does not compare faces, guess a name, or save/send camera frames, landmarks, or face features.
- Google ML Kit face detection is provided for Android and iOS. This GitHub Pages site is a browser app, so its equivalent web implementation uses MediaPipe. A native Android/iOS build would be needed to use the ML Kit SDK itself.
- The microphone is requested automatically when hands-free is enabled (enabled by default). After Firebase sign-in, App Check, and the server function are configured, the microphone audio is sent to the OpenAI Realtime service for wake phrase detection and conversation while the page remains open. Browser camera and microphone permission prompts still require the device owner to allow access. Use **사람 정보 → 카메라 끄기** to stop camera processing or the hands-free switch to stop microphone capture.
- Supported wake phrases are `Hey Kan`, `Hi Kan`, `헤이 칸`, and `하이칸`. The UI includes idle blinking, listening, thinking, searching, greeting, curious, excited, surprised, worried, sad, sleepy, confused, proud, smile, wink, dazed, shiver, and dizzy eye states.

## User profiles and memory

- Log in, open **사람 정보**, and select a profile yourself to connect it to the current session. When the camera sees an unconnected face, Kan asks which profile to use or offers registration. It never decides identity from facial data.
- A profile receives an account-scoped ID such as `user_001`; up to 20 profiles can be active for one Firebase account. Profiles, preferences, explicitly requested memories, and recent conversation turns are stored in Supabase through Firebase callable functions.
- The profile screen can show stored data and delete an individual profile. **계정 삭제** removes all profiles and cascaded memory/conversation rows before deleting the Firebase account. An older version may have saved local face templates; the new version never uses them and offers a separate delete control for those old local files.

## Set up Firebase, Supabase, and voice

The Firebase web configuration is specific to a Firebase project. It cannot be looked up without access to that project. Do not paste a Supabase secret key, OpenAI key, or Google service-account credential into the website, GitHub files, or this chat. A parent, guardian, or school project owner should create the projects and manage any billing and secrets.

1. In Firebase Console, create or choose a project, add a Web app, and copy its `apiKey`, `authDomain`, `projectId`, and `appId` from **Project settings → Your apps**. Enable Google and Email/Password sign-in. Apple sign-in is optional and also needs Apple Developer setup.
2. Register the GitHub Pages hostname in Firebase Authentication's authorized domains. Set up Firebase App Check for the Web app with reCAPTCHA Enterprise and copy its site key.
3. In Supabase, create a project and run `supabase/schema.sql` in **SQL Editor**. Public browser roles have no access to the data tables; the schema enables RLS, and the server uses the Supabase secret key.
4. In Google Cloud Secret Manager, create secrets named `OPENAI_API_KEY`, `SUPABASE_URL`, and `SUPABASE_SECRET_KEY`. Grant the Firebase Functions runtime account access to those secrets. Keep the Supabase secret key on the server; it bypasses database row-level security by design.
5. Set up GitHub Actions Workload Identity Federation for this repository and grant its deployment service account permission to deploy Firebase Functions and read those Secret Manager secrets. Add the following repository **Variables** under **Settings → Secrets and variables → Actions → Variables**:
   - `FIREBASE_PROJECT_ID`: the Firebase project ID.
   - `GCP_WORKLOAD_IDENTITY_PROVIDER`: the full Google Workload Identity Provider resource name.
   - `FIREBASE_DEPLOY_SERVICE_ACCOUNT`: the deployment service-account email.
6. Open Kan, triple-tap the screen, go to **계정**, and enter the Firebase Web app values and App Check site key. Register or sign in. The Firebase web configuration and App Check site key are public client values; they do not replace the server secrets.
7. In GitHub, open **Actions → Deploy Kan voice functions → Run workflow**. Once it succeeds, reload Kan. Camera detection works independently; Firebase login, App Check, backend deployment, and the OpenAI secret are required for voice and Supabase memory to connect.

The functions require Firebase Authentication and App Check. Every memory operation derives the owner UID from the verified Firebase token and scopes database access to that UID. The browser never receives the Supabase secret key or permanent OpenAI key. Conversations are stored only when a profile was explicitly selected.

## GitHub Pages

Publish the repository root from the `main` branch in **Settings → Pages**. GitHub Pages serves `index.html` but cannot run server functions; the voice and Supabase features need the separate Firebase Functions workflow above.
