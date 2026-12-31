# SoundDetectionApp

## Getting started

1. Clone the repo.
2. Download the name/word detection model (it is too large for git):

   ```sh
   ./scripts/setup-models.sh
   ```

   This downloads `VohoModel.zip` from the
   [`VohoModel-v1` release](https://github.com/re1k/SoundDetectionApp/releases/tag/VohoModel-v1),
   verifies it, and unzips it into `SoundDetectionApp/VohoModel/`.
3. Open `SoundDetectionApp.xcodeproj` in Xcode and run.

If `VohoModel` shows in red in Xcode, or the console prints
`VohoModel folder: not found`, step 2 was skipped.

## Updating the model

`SoundDetectionApp/VohoModel/` is in `.gitignore` — never commit it.
To publish a new version:

1. `cd SoundDetectionApp && ditto -c -k --keepParent VohoModel ~/Desktop/VohoModel.zip`
2. Create a new GitHub release (e.g. `models-v2`) and attach the zip.
3. Update `MODEL_URL` and `MODEL_SHA256` (`shasum -a 256 VohoModel.zip`) in
   `scripts/setup-models.sh`, and commit.
