### How to deploy

A push to `main` deploys the website (`.github/workflows/website-workflow.yml`). To deploy again without a push, run that workflow on `main` from the Actions tab.

The workflow needs the repository secret `FIREBASE_SERVICE_ACCOUNT`: the JSON key of a service account of the Firebase project `mixafy-5fb57` that can deploy to Hosting. `firebase init hosting:github` can create the account, but it saves the secret with another name and adds its own workflow files.

To deploy by hand:

firebase login

firebase deploy --only hosting
