# Kan

Kan is a full-screen voice companion interface for GitHub Pages. It uses Firebase Authentication, Firebase App Check, authenticated Firebase callable functions, and the OpenAI Realtime API. Browser speech synthesis and browser speech recognition are not used.

## What runs in the browser

- The ten-segment ring appears only while speech is being recognized, then fills one segment at a time. The eyes keep a fixed width and move toward the pointer; their pill shape becomes a tight `><` when hurt, `^^` when happy, and a drooping `ㅠㅠ` when sad.
- The four wake phrases are `Hey Kan`, `Hi Kan`, `헤이 칸`, and `하이칸`.
- A short-lived Realtime token is issued by an authenticated, App Check protected Firebase function. The permanent OpenAI API key stays in Google Secret Manager.
- Voice conversations use `gpt-realtime-2.1-mini`; live web search uses the Responses API with `gpt-6.2-astra` and the hosted web search tool.
- The settings screen opens after three quick taps. Face templates and reminders stay in this browser's local storage.
- While hands-free is on, live microphone audio is sent to OpenAI for wake-word detection and conversation. Turn hands-free off when Kan should stop listening. API usage may be billed to the project owner.

## One-time project setup

An adult or school project owner should set up the Firebase and OpenAI projects and manage any billing. Do not put an OpenAI API key or Google service-account key in this repository, the website settings, or a chat message.

1. In Firebase, enable Email/Password sign-in and optionally Apple sign-in. Register the GitHub Pages hostname under Authentication's authorized domains.
2. In Firebase App Check, register the web app with reCAPTCHA Enterprise and add the GitHub Pages hostname to its allowed domains.
3. In Google Cloud Secret Manager, create a secret named `OPENAI_API_KEY` and add the project's OpenAI API key as its value. The function reads this secret at runtime.
4. Configure Google Cloud Workload Identity Federation for this GitHub repository and grant its deployment service account permission to deploy Firebase Functions and read the `OPENAI_API_KEY` secret. This avoids storing a long-lived Google credential in GitHub.
5. In GitHub, add these repository variables under **Settings → Secrets and variables → Actions → Variables**:
   - `FIREBASE_PROJECT_ID`: the Firebase project ID.
   - `GCP_WORKLOAD_IDENTITY_PROVIDER`: the full Google Workload Identity Provider resource name.
   - `FIREBASE_DEPLOY_SERVICE_ACCOUNT`: the deployment service-account email.
6. In Kan, triple-tap the screen, open **계정**, and enter the Firebase web app's `apiKey`, `authDomain`, `projectId`, `appId`, and App Check site key. These are public web configuration values, not secret keys. Sign in.
7. In GitHub, open **Actions → Deploy Kan voice functions → Run workflow**. When that run succeeds, return to Kan, open **핸즈프리 반응**, and enable the microphone.

For Email/Password accounts, Kan requires email verification and a password of at least 12 characters. Apple sign-in also requires Apple Developer credentials and Firebase Apple provider configuration.

## GitHub Pages

Publish the repository root on the `main` branch in **Settings → Pages**. The existing site name is Kan. Updating `index.html` publishes the visual interface; deploying the Firebase functions is a separate workflow because GitHub Pages cannot run server code.

## Privacy and security

The callable functions require Firebase Authentication and Firebase App Check. They rate-limit each signed-in user and issue a short-lived OpenAI Realtime token. The permanent OpenAI API key is read only by the backend function from Secret Manager. The ten enrollment slots, face images, embeddings, and reminders remain in the browser's local storage; they are not synced to Firebase. Register faces only with the person's permission.
