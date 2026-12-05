# Lumen

Lumen is a single-page browser prototype. GitHub Pages can serve `index.html` over HTTPS, so camera and microphone permission prompts can work in supported browsers.

## Firebase Authentication setup

The app supports Firebase email and password sign-in with email verification, password reset, and optional Apple sign-in. Sign-in is held only for the current browser tab session. Face images and face embeddings stay in this browser's local storage; Firebase login does not sync or encrypt them.

1. Create a Firebase project and register a Web app.
2. Enable only the sign-in providers you intend to use. Apple also needs Apple Developer credentials and Firebase provider setup.
3. In Firebase Authentication settings, set a password policy of at least 12 characters, keep email-enumeration protection enabled, and allow only the deployed site domain.
4. Configure the Firebase Web app in Lumen's Account settings using `apiKey`, `authDomain`, `projectId`, and `appId`.
5. The Firebase web config/API key identifies the project and is public by design. Never put service-account keys, private keys, or account passwords in this repository. Firebase's API key restrictions, Auth settings, quotas, and Security Rules provide protection; the web key is not an authorization secret.

## GitHub Pages

Publish this repository with GitHub Pages from the `main` branch and `/ (root)`. Then add the exact `*.github.io` site hostname to Firebase Authentication's authorized domains. No terminal is needed for the GitHub Pages setup.

This prototype does not use Firestore or Cloud Storage. If cloud storage is added later, create restrictive Security Rules and App Check before storing data.
