# CC 207B Unit 7 Exercise

**Live site** [Mark Henry Alejandro Profile](https://marcenrique.github.io/my-profile/)

## Unit 8 release

1. Push this project to its own public repository. Set **Settings → Pages → Source** to **GitHub Actions**. Set the repository variables `SANITY_PROJECT_ID` and `SANITY_DATASET`, and set the repository secret `OMDB_KEY` to your activated key. Add the GitHub Pages origin to **Sanity Manage → API → CORS Origins**. Confirm that the published `pick` documents return through the Sanity Content Lake.
2. To generate an installable APK, open **Actions → Build Android APK → Run workflow** and download the `my-profile-android-apk` artifact. Extract `app-release.apk` from the downloaded archive. This build uses the configured Sanity project and OMDb secret. The APK is signed with the Flutter debug signing configuration for testing, not Play Store distribution.
3. For local builds, create the ignored `release-defines.json` with `SANITY_PROJECT_ID`, `SANITY_DATASET`, and `OMDB_KEY`. Run both `flutter build apk --release --dart-define-from-file=release-defines.json` and `flutter build apk --debug --dart-define-from-file=release-defines.json`. On Windows, compare the sizes with `Get-ChildItem build/app/outputs/flutter-apk/*.apk | Select-Object Name,Length`.
4. Test photos, the bark sound, Open Library, OMDb, and My Picks on the hosted site and Android. Capture the phone’s app settings showing 1.1.0. Upload the release APK to Drive and give your instructor access.
5. To verify the web bundle contains the OMDb key without revealing its value, build with `flutter build web --release --dart-define-from-file=release-defines.json`, then use PowerShell:

   ```powershell
   $config = Get-Content -Raw release-defines.json | ConvertFrom-Json
   if (-not $config.OMDB_KEY) { throw "OMDB_KEY is missing" }
   $bundle = Get-Content -Raw build/web/main.dart.js
   [regex]::Matches($bundle, [regex]::Escape($config.OMDB_KEY)).Count
   ```

My Profile now has a **Shelf** destination with three tabs. **My Picks** reads your published recommendations from Sanity. **Books** searches Open Library. **Movies** searches OMDb. The copy button on a search result copies the ID to paste into Sanity.

## Set up Sanity

1. Create or select a Sanity project and dataset. In Sanity Studio, add a document type named `pick` and publish four records.
2. Use the fields below.

   | Field | Sanity type |
   | --- | --- |
   | `title` | String |
   | `kind` | String list with `book` and `movie` |
   | `externalId` | String |
   | `note` | Text |

3. Sanity documents with `_type: "pick"` are queried by the app. Draft documents are not included from the published dataset. Create and publish two books and two movies. Copy their IDs from search results and write a short note in your own words about why you recommend each one.

   | Title to search | Kind | Example external ID |
   | --- | --- | --- |
   | The Hobbit | `book` | `OL27482W` |
   | Pride and Prejudice | `book` | `OL66554W` |
   | Interstellar | `movie` | `tt0816692` |
   | Inception | `movie` | `tt1375666` |

[Sanity GROQ documentation](https://www.sanity.io/docs/groq)

## Run the app

[Request and activate a free OMDb API key](https://www.omdbapi.com/apikey.aspx). Substitute your activated key for `your-key` in the local command. Keep the key out of GitHub and screenshots.

```powershell
flutter pub get
flutter run -d chrome --dart-define=SANITY_PROJECT_ID=your-project-id --dart-define=SANITY_DATASET=production --dart-define=OMDB_KEY=your-key
```

For an Android emulator, use `flutter devices` to find its device ID and replace `chrome` with that ID. Sanity requests use HTTPS and do not require a local emulator URL.

## Verify and capture evidence

- Search a book and a movie with three or more characters. Check the result list and copy-button feedback.
- Open **My Picks** and confirm that all four published records appear. Tap a book and a movie to check that each detail screen shows your recommendation and the API summary.
- Edit one note in Sanity and publish the change. Pull down on **My Picks** to confirm that the new note appears.
- Add screenshots of the running app to **Evidences** in the exercise document. Useful views include the published picks, a pick detail, book search, and movie search.

The local Flutter project is named `alejandro_unit7_exercise`. Follow the class repository's submission conventions when you upload. The Unit 6 submission used `A/MARK_HENRY_ALEJANDRO/ALEJANDRO-EXERCISE_6`; the corresponding Unit 7 folder would be `A/MARK_HENRY_ALEJANDRO/ALEJANDRO-EXERCISE_7`.

[Class submission repository](https://github.com/WVSU-BSIT-Batch-2028/CC-207B_26-27_Activities)
