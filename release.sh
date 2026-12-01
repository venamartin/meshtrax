#!/bin/bash

# Guard: detect CRLF corruption (Windows line endings break bash parsing)
if file "$0" 2>/dev/null | grep -q "CRLF"; then
    echo "ERROR: release.sh has Windows (CRLF) line endings. Fix with:"
    echo "       sed -i 's/\r//' release.sh   (on Git Bash)"
    echo "  or:  dos2unix release.sh"
    exit 1
fi

# Default flag values
BUILD_APK=false
BUILD_WINDOWS=false
BUILD_LINUX=false
BUILD_MSIX=false
PUBLISH_PLAY=false
PUBLISH_MSSTORE=false
PUBLISH_IOS=false
PUBLISH_MACOS=false
APPEND_ONLY=false

# 1. Parse Command Line Arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --apk) BUILD_APK=true ;;
        --ios) PUBLISH_IOS=true ;;
        --macos) PUBLISH_MACOS=true ;;
        --windows) BUILD_WINDOWS=true ;;
        --linux) BUILD_LINUX=true ;;
        --msix) BUILD_WINDOWS=true; BUILD_MSIX=true ;;
        --play) PUBLISH_PLAY=true ;;
        --msstore) BUILD_MSIX=true; PUBLISH_MSSTORE=true ;;
        --append) APPEND_ONLY=true ;;
        *) echo "ERROR: Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

# Check if at least one platform was selected
if [ "$BUILD_APK" = false ] && [ "$BUILD_WINDOWS" = false ] && [ "$BUILD_LINUX" = false ] && [ "$PUBLISH_PLAY" = false ] && [ "$PUBLISH_MSSTORE" = false ] && [ "$PUBLISH_IOS" = false ] && [ "$PUBLISH_MACOS" = false ]; then
    echo "ERROR: Please specify a platform (e.g., ./release.sh --apk, ./release.sh --windows, ./release.sh --msix, ./release.sh --linux, ./release.sh --play, ./release.sh --msstore, ./release.sh --ios, ./release.sh --macos)"
    exit 1
fi

# Guard: no release with the remote bench built in (lib/services/
# dev_remote_service.dart). A bench build script reads REMOTE_KEY and passes
# it as the MESHTRAX_REMOTE_KEY define; refuse while either is set.
for remote_var in REMOTE_KEY MESHTRAX_REMOTE_KEY; do
    if [ -n "${!remote_var:-}" ]; then
        echo "ERROR: $remote_var is set in this shell, and a release must never have the remote bench."
        echo "       Run: unset $remote_var   (then start again)"
        exit 1
    fi
done

# Guard: without android/key.properties, Gradle quietly signs a release APK
# with the debug key, and that APK won't install over the app from Play or an
# earlier release. A wrong key.properties already fails the build.
if [ "$BUILD_APK" = true ] && [ ! -f android/key.properties ]; then
    echo "ERROR: android/key.properties is missing, so the APK would be signed with the debug key."
    exit 1
fi

PUBLISH_APPLE=false
if [ "$PUBLISH_IOS" = true ] || [ "$PUBLISH_MACOS" = true ]; then
    PUBLISH_APPLE=true
fi

# Store-only runs (e.g. ./release.sh --play or --msstore to retry a failed
# upload) build and publish to the stores without touching GitHub releases or tags.
GITHUB_RELEASE=false
if [ "$BUILD_APK" = true ] || [ "$BUILD_WINDOWS" = true ] || [ "$BUILD_LINUX" = true ]; then
    GITHUB_RELEASE=true
fi

# Helper function to zip a directory cross-platform
zip_directory() {
    local source_dir=$1
    local dest_zip=$2
    
    if command -v zip &> /dev/null; then
        local root_dir=$(pwd)
        pushd "$source_dir" > /dev/null
        zip -r "$root_dir/$dest_zip" ./*
        popd > /dev/null
    elif command -v 7z &> /dev/null || command -v 7z.exe &> /dev/null || [ -f "/c/Program Files/7-Zip/7z.exe" ]; then
        local z7_cmd="7z"
        if ! command -v 7z &> /dev/null && ! command -v 7z.exe &> /dev/null; then
            z7_cmd="/c/Program Files/7-Zip/7z.exe"
        fi
        if [ -f "$dest_zip" ]; then
            rm "$dest_zip"
        fi
        local root_dir=$(pwd)
        pushd "$source_dir" > /dev/null
        "$z7_cmd" a -tzip "$root_dir/$dest_zip" *
        popd > /dev/null
    elif command -v powershell.exe &> /dev/null; then
        # Remove old zip if it exists to avoid Compress-Archive appending/erroring
        if [ -f "$dest_zip" ]; then
            rm "$dest_zip"
        fi
        # Using PowerShell to compress the archive
        powershell.exe -Command "Compress-Archive -Path '${source_dir}/*' -DestinationPath '${dest_zip}' -Force"
    else
        echo "ERROR: Neither 'zip', '7z', nor 'powershell.exe' found. Cannot create zip archive."
        return 1
    fi
}

# Flutter emits the Linux bundle - and caches its engine - under the host
# architecture, so nothing Linux-related can be hardcoded to x64.
case "$(uname -m)" in
    x86_64)        LINUX_ARCH="x64" ;;
    aarch64|arm64) LINUX_ARCH="arm64" ;;
    *)             LINUX_ARCH="" ;;
esac

# Guard: a desktop bundle must ship the RELEASE Flutter engine. A debug or
# profile engine cannot load the AOT snapshot, so the app exits immediately
# with no window. This shipped broken for Windows in v1.7.7.
verify_release_engine() {
    local platform=$1
    local bundle_dir=$2

    local engine_rel aot_rel artifact_base
    case "$platform" in
        windows)
            engine_rel="flutter_windows.dll"
            aot_rel="data/app.so"
            artifact_base="windows-x64"
            ;;
        linux)
            engine_rel="lib/libflutter_linux_gtk.so"
            aot_rel="lib/libapp.so"
            artifact_base="linux-$LINUX_ARCH"
            ;;
        *)
            echo "ERROR: verify_release_engine: unsupported platform '$platform'."
            return 1
            ;;
    esac

    local bundle_engine="$bundle_dir/$engine_rel"
    if [ ! -f "$bundle_engine" ]; then
        echo "ERROR: $bundle_engine is missing. Cannot verify the Flutter engine."
        return 1
    fi
    if [ ! -f "$bundle_dir/$aot_rel" ]; then
        echo "ERROR: $bundle_dir/$aot_rel is missing. This is not an AOT release build."
        return 1
    fi

    local flutter_bin
    flutter_bin=$(command -v flutter)
    if [ -z "$flutter_bin" ]; then
        echo "ERROR: 'flutter' is not on PATH. Cannot verify the Flutter engine."
        return 1
    fi

    local flutter_root engine_cache engine_name
    flutter_root=$(cd "$(dirname "$flutter_bin")/.." && pwd)
    engine_cache="$flutter_root/bin/cache/artifacts/engine"
    engine_name=$(basename "$engine_rel")

    local reference="$engine_cache/$artifact_base-release/$engine_name"
    if [ ! -f "$reference" ]; then
        echo "ERROR: Release engine artifact not found at:"
        echo "       $reference"
        echo "       Run 'flutter precache --$platform' and build again."
        return 1
    fi

    local bundle_sha reference_sha
    bundle_sha=$(sha1sum "$bundle_engine" | cut -d' ' -f1)
    reference_sha=$(sha1sum "$reference" | cut -d' ' -f1)

    if [ "$bundle_sha" = "$reference_sha" ]; then
        echo "VERIFY: $platform release engine confirmed ($bundle_sha)."
        return 0
    fi

    # Name the variant that actually got bundled — debug is the usual culprit.
    local matched="unrecognised (possibly stripped or post-processed)"
    local variant candidate
    for variant in "$artifact_base" "$artifact_base-profile"; do
        candidate="$engine_cache/$variant/$engine_name"
        if [ -f "$candidate" ] && [ "$(sha1sum "$candidate" | cut -d' ' -f1)" = "$bundle_sha" ]; then
            case "$variant" in
                *-profile) matched="the PROFILE engine" ;;
                *)         matched="the DEBUG engine" ;;
            esac
            break
        fi
    done

    echo "ERROR: The $platform bundle does not carry the release Flutter engine."
    echo "       bundled:  $bundle_sha  ($(stat -c%s "$bundle_engine") bytes) - $matched"
    echo "       expected: $reference_sha  ($(stat -c%s "$reference") bytes)"
    echo "       Such an engine cannot load $aot_rel, so the app exits"
    echo "       immediately with no window. Refusing to package it."
    echo "       Fix: flutter clean && flutter build $platform --release"
    return 1
}

# Opens the store "What's new" notes in an editor until they are valid. One
# file serves every store, so it is held to the strictest limit (Play: 500).
collect_release_notes() {
    NOTES_FILE="$DIST_DIR/whatsnew-v$VERSION.txt"
    mkdir -p "$DIST_DIR"

    local open_editor=true
    if [ -f "$NOTES_FILE" ]; then
        echo "PROMPT: Reuse the existing store notes in $NOTES_FILE? (y/n)"
        read -r REUSE_NOTES
        if [ "$REUSE_NOTES" = "y" ]; then
            open_editor=false
        else
            rm "$NOTES_FILE"
        fi
    fi

    if [ ! -f "$NOTES_FILE" ]; then
        local last_tag range
        last_tag=$(git describe --tags --abbrev=0 2>/dev/null)
        range=${last_tag:+$last_tag..HEAD}
        {
            echo "# What's new in v$VERSION, shown on the store listings (max 500 characters)."
            echo "# Lines starting with # are ignored."
            echo "# Commits since ${last_tag:-the start}:"
            git log ${range:--20} --no-merges --format='#   %s'
        } > "$NOTES_FILE"
    fi

    local notes length
    while true; do
        if [ "$open_editor" = true ]; then
            ${VISUAL:-${EDITOR:-nano}} "$NOTES_FILE"
        fi
        open_editor=true

        notes=$(grep -v '^[[:space:]]*#' "$NOTES_FILE" | tr -d '\r' | sed -e '/[^[:space:]]/,$!d')
        length=$(printf '%s' "$notes" | LC_ALL=C.UTF-8 wc -m | tr -d ' ')
        if [ -z "$notes" ]; then
            echo "ERROR: The store notes are empty."
        elif [ "$length" -gt 500 ]; then
            echo "ERROR: The store notes are $length characters; the limit is 500."
        else
            echo "SUCCESS: Store notes ready ($length characters)."
            return 0
        fi
    done
}

# Archives the App Store build into Xcode's Organizer, so a failed upload can
# also be finished by hand there (Distribute App).
archive_apple() {
    local platform=$1 name=iOS
    [ "$platform" = macos ] && name=macOS
    local archive="$HOME/Library/Developer/Xcode/Archives/$(date +%F)/MeshTrax $name $VERSION ($BUILD_NUMBER).xcarchive"

    echo "BUILD: Archiving $name v$VERSION ($BUILD_NUMBER) for the App Store..."
    flutter build "$platform" --release --config-only "${GIPHY_DEFINE[@]}" || return 1
    rm -rf "$archive"
    xcodebuild archive -quiet -workspace "$platform/Runner.xcworkspace" -scheme Runner \
        -configuration Release -destination "generic/platform=$name" -archivePath "$archive" \
        -allowProvisioningUpdates || return 1

    local plist="$archive/Info.plist" built
    built="$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleShortVersionString' "$plist")+$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' "$plist")"
    if [ "$built" != "$VERSION+$BUILD_NUMBER" ]; then
        echo "ERROR: The $name archive is $built, not $VERSION+$BUILD_NUMBER from pubspec.yaml."
        return 1
    fi

    # The Mac App Store requires the sandbox, and USB radios need the serial
    # entitlement inside it (a temporary-exception path never matched a port).
    if [ "$platform" = macos ]; then
        local entitlements
        entitlements=$(codesign -d --entitlements - --xml "$archive/Products/Applications/MeshTrax.app" 2>/dev/null)
        for key in com.apple.security.app-sandbox com.apple.security.device.serial; do
            if ! grep -q "$key" <<< "$entitlements"; then
                echo "ERROR: The macOS archive is missing the $key entitlement."
                return 1
            fi
        done
    fi

    echo "FILE: $archive (App Store only, not GitHub)"
    if [ "$platform" = ios ]; then
        IOS_ARCHIVE="$archive"
    else
        MACOS_ARCHIVE="$archive"
        echo "TESTING: Try the Mac build before the upload: open \"$archive/Products/Applications/MeshTrax.app\""
    fi
}

# Uploads with the Apple account signed in under Xcode > Settings > Accounts.
# Nothing is submitted for review: that, the version and its What's New are
# done in App Store Connect.
upload_apple() {
    local name=$1 archive=$2 out="$DIST_DIR/appstore-$1"
    echo "PUBLISH: Uploading $name v$VERSION ($BUILD_NUMBER) to App Store Connect..."
    rm -rf "$out"
    xcodebuild -exportArchive -archivePath "$archive" \
        -exportOptionsPlist tool/ExportOptions-appstore.plist \
        -exportPath "$out" -allowProvisioningUpdates
    if [ $? -ne 0 ]; then
        echo "ERROR: App Store Connect upload failed for $name."
        echo "       On \"No Accounts\", \"Failed to Use Accounts\" or \"App Store Connect access ... is required\","
        echo "       sign in again under Xcode > Settings > Accounts, then upload the same archive:"
        echo "       xcodebuild -exportArchive -archivePath \"$archive\" -exportOptionsPlist tool/ExportOptions-appstore.plist -exportPath \"$out\" -allowProvisioningUpdates"
        echo "       or use Distribute App in Xcode's Organizer."
        return 1
    fi
}

# Uploads only on a y, so the archives can be tried first. Anything else
# leaves them in the Organizer and counts as a failed store.
publish_apple() {
    echo "PROMPT: Upload v$VERSION ($BUILD_NUMBER) to App Store Connect? (y/n)"
    read -r UPLOAD_APPLE
    if [ "$UPLOAD_APPLE" != "y" ]; then
        echo "INFO: Not uploaded. The archives stay in Xcode's Organizer (Distribute App)."
        return 1
    fi
    local failed=0
    if [ "$PUBLISH_IOS" = true ]; then
        upload_apple iOS "$IOS_ARCHIVE" || failed=1
    fi
    if [ "$PUBLISH_MACOS" = true ]; then
        upload_apple macOS "$MACOS_ARCHIVE" || failed=1
    fi
    [ "$failed" -eq 0 ] || return 1
    grep -v '^[[:space:]]*#' "$NOTES_FILE" | tr -d '\r' | sed -e '/[^[:space:]]/,$!d' | LC_ALL=C.UTF-8 pbcopy
    echo "NEXT: In App Store Connect: + version $VERSION, paste What's New (on the clipboard),"
    echo "      Add Build $BUILD_NUMBER once it has processed, Save, Add for Review, Submit."
}

# Each store is tried even when another failed, so a retry names only the
# store that failed.
publish_stores() {
    local failed=0
    if [ "$PUBLISH_PLAY" = true ]; then
        echo "PUBLISH: Uploading v$VERSION to Google Play (production)..."
        uv run tool/play_upload.py upload --aab "$AAB_DEST" --notes-file "$NOTES_FILE"
        if [ $? -ne 0 ]; then
            echo "ERROR: Google Play upload failed. Retry Play alone with: ./release.sh --play"
            failed=1
        fi
    fi
    if [ "$PUBLISH_MSSTORE" = true ]; then
        echo "PUBLISH: Submitting v$VERSION to the Microsoft Store..."
        uv run tool/msstore_upload.py upload --msix "$MSIX_DEST" --notes-file "$NOTES_FILE"
        if [ $? -ne 0 ]; then
            echo "ERROR: Microsoft Store submission failed. Retry the Store alone with: ./release.sh --msstore"
            failed=1
        fi
    fi
    if [ "$PUBLISH_APPLE" = true ]; then
        publish_apple || failed=1
    fi
    if [ "$failed" -ne 0 ] && [ "$GITHUB_RELEASE" = true ]; then
        echo "       The GitHub release is done; retry only the failed store."
    fi
    [ "$failed" -eq 0 ] && update_whatsnew
    return $failed
}

# Adds the store notes to docs/whatsnew.md as the newest section. Master only
# changes through PRs, so this goes on its own branch with a PR to merge.
update_whatsnew() {
    local doc="docs/whatsnew.md"
    if [ -z "$NOTES_FILE" ] || [ ! -f "$NOTES_FILE" ] || [ ! -f "$doc" ]; then
        return 0
    fi
    if grep -q "^## $VERSION\$" "$doc"; then
        echo "INFO: $doc already has v$VERSION."
        return 0
    fi

    echo "PROMPT: Open a PR adding v$VERSION to $doc? (y/n)"
    read -r ADD_WHATSNEW
    [ "$ADD_WHATSNEW" = "y" ] || return 0

    local branch="docs/whatsnew-v$VERSION"
    local section="$DIST_DIR/whatsnew-v$VERSION.md"
    {
        echo "## $VERSION"
        echo ""
        grep -v '^[[:space:]]*#' "$NOTES_FILE" | tr -d '\r' \
            | sed -e 's/^[[:space:]]*•[[:space:]]*//' -e 's/^[[:space:]]*[-*][[:space:]]*//' \
                -e '/^[[:space:]]*$/d' -e 's/^/- /'
        echo ""
    } > "$section"

    git checkout -b "$branch" || return 0
    awk -v section="$section" '
        !done && /^## / { while ((getline line < section) > 0) print line; done = 1 }
        { print }
        END { if (!done) { print ""; while ((getline line < section) > 0) print line } }
    ' "$doc" > "$doc.tmp" && mv "$doc.tmp" "$doc"
    git add "$doc"
    git commit -m "docs: what's new in v$VERSION" \
        && git push -u origin "$branch" \
        && gh pr create --base master --title "docs: what's new in v$VERSION" \
            --body "Store notes for v$VERSION added to $doc."
    if [ $? -ne 0 ]; then
        echo "ERROR: Could not open the whatsnew PR. Finish it from branch $branch."
    fi
    git checkout master
}

# 2. Safety Checks: Uncommitted Changes
if [ -n "$(git status --porcelain | grep -v 'release.sh' | grep -v 'dist/')" ]; then
  echo "ERROR: You have uncommitted changes. Please commit or stash them first."
  git status -s | grep -v 'release.sh' | grep -v 'dist/'
  exit 1
fi

# 2b. Safety Checks: Must be on master branch
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "master" ]; then
    echo "ERROR: Releases must be built from the 'master' branch."
    echo "       You are currently on '$CURRENT_BRANCH'."
    echo "       Please switch to master and merge your changes before releasing."
    exit 1
fi

# 3. Safety Checks: Verify Remote Sync
UPSTREAM=$(git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null)
if [ -z "$UPSTREAM" ]; then
    echo "ERROR: No upstream branch found. Have you pushed this branch to GitHub yet?"
    exit 1
fi

LOCAL=$(git rev-parse @)
REMOTE=$(git rev-parse @{u})
if [ "$LOCAL" != "$REMOTE" ]; then
    echo "ERROR: Your local branch is not in sync with GitHub. Push your commits first."
    exit 1
fi

# 4. Extract Version from pubspec.yaml
VERSION=$(grep '^version: ' pubspec.yaml | sed 's/version: //; s/+.*//' | tr -d '\r' | tr -d ' ')
BUILD_NUMBER=$(grep '^version: ' pubspec.yaml | sed 's/.*+//' | tr -d '\r' | tr -d ' ')

if [ -z "$VERSION" ]; then
    echo "ERROR: Could not find version number in pubspec.yaml"
    exit 1
fi

DIST_DIR="dist"

# 4b. Store preflight: fail on missing credentials or a reused build number
# now, not after a ten-minute build.
if [ "$PUBLISH_PLAY" = true ] || [ "$PUBLISH_MSSTORE" = true ]; then
    if ! command -v uv &> /dev/null; then
        echo "ERROR: 'uv' is not on PATH; it runs the store upload tools in tool/."
        exit 1
    fi
fi
if [ "$PUBLISH_PLAY" = true ]; then
    if ! [[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
        echo "ERROR: pubspec.yaml version has no +build number (Play versionCode)."
        exit 1
    fi
    uv run tool/play_upload.py check --version-code "$BUILD_NUMBER"
    if [ $? -ne 0 ]; then
        echo "ERROR: Google Play preflight failed. See docs/store/google-play-notes.md."
        exit 1
    fi
fi
if [ "$PUBLISH_MSSTORE" = true ]; then
    uv run tool/msstore_upload.py check --version "$VERSION"
    if [ $? -ne 0 ]; then
        echo "ERROR: Microsoft Store preflight failed. See docs/store/microsoft-store-notes.md."
        exit 1
    fi
fi
if [ "$PUBLISH_APPLE" = true ] && ! command -v xcodebuild &> /dev/null; then
    echo "ERROR: --ios and --macos need a Mac with Xcode."
    exit 1
fi
if [ "$PUBLISH_PLAY" = true ] || [ "$PUBLISH_MSSTORE" = true ] || [ "$PUBLISH_APPLE" = true ]; then
    collect_release_notes
fi

# 5. Check for Tag Collision
if [ "$GITHUB_RELEASE" = false ]; then
    echo "SUCCESS: Preparation complete. Store-only release of v$VERSION (no GitHub release)"
elif [ "$APPEND_ONLY" = false ]; then
    if git rev-parse "v$VERSION" >/dev/null 2>&1; then
        echo "ERROR: Tag v$VERSION already exists locally or on GitHub."
        echo "Please increment the version in pubspec.yaml before releasing."
        exit 1
    fi
    echo "SUCCESS: Preparation complete. Ready to build v$VERSION"
else
    echo "SUCCESS: Preparation complete. Appending to existing release v$VERSION"
fi

# 6. Clean and Build Phase
echo "INFO: Running flutter clean..."
flutter clean
flutter pub get

# A registrant left over from an integration-test run breaks the release
# build; see the script for why. Must run AFTER 'flutter pub get' above,
# which is itself capable of regenerating the contaminated file.
bash tool/strip_integration_registrant.sh

# Sets GIPHY_DEFINE from the untracked giphy.key when present.
source tool/giphy_define.sh

if [ "$PUBLISH_APPLE" = true ] && [ ${#GIPHY_DEFINE[@]} -eq 0 ]; then
    echo "ERROR: App Store builds need the project's Giphy key in giphy.key."
    exit 1
fi
if [ "$PUBLISH_IOS" = true ]; then
    archive_apple ios || { echo "ERROR: iOS App Store archive failed."; exit 1; }
fi
if [ "$PUBLISH_MACOS" = true ]; then
    archive_apple macos || { echo "ERROR: macOS App Store archive failed."; exit 1; }
fi

if [ "$PUBLISH_PLAY" = true ]; then
    # buildaab.sh refuses to build without the upload keystore, which Play needs.
    bash buildaab.sh
    if [ $? -ne 0 ]; then
        echo "ERROR: App bundle build failed."
        exit 1
    fi
    mkdir -p "$DIST_DIR"
    AAB_DEST="$DIST_DIR/meshtrax-v$VERSION.aab"
    cp build/app/outputs/bundle/release/app-release.aab "$AAB_DEST" || exit 1
    echo "FILE: $AAB_DEST (Google Play only, not GitHub)"
fi

if [ "$BUILD_APK" = true ]; then
    echo "BUILD: Starting Android Production Build (arm64-v8a)..."
    flutter build apk --release --split-per-abi "${GIPHY_DEFINE[@]}"
    
    if [ $? -eq 0 ]; then
        mkdir -p "$DIST_DIR"
        
        # arm64-v8a only — covers all modern Android devices (2016+)
        SOURCE_PATH="build/app/outputs/flutter-apk"
        SOURCE_APK="$SOURCE_PATH/app-arm64-v8a-release.apk"
        SOURCE_SHA1="$SOURCE_PATH/app-arm64-v8a-release.apk.sha1"
        
        BASE_NAME="meshtrax-v$VERSION-arm64.apk"
        DEST_APK="$DIST_DIR/$BASE_NAME"
        APK_DEST_SHA1="$DIST_DIR/$BASE_NAME.sha1"
        
        # Move APK and SHA1
        mv "$SOURCE_APK" "$DEST_APK"
        if [ -f "$SOURCE_SHA1" ]; then
            mv "$SOURCE_SHA1" "$APK_DEST_SHA1"
        else
            echo "INFO: Generating new SHA1 checksum..."
            sha1sum "$DEST_APK" | cut -d' ' -f1 > "$APK_DEST_SHA1"
        fi
        
        echo "SUCCESS: Android build complete."
        echo "LOCATION: Artifacts are in '$DIST_DIR/'"
        echo "--------------------------------------------------"
        echo "TESTING: Now is the time to install the APK on your device and test."
        echo "FILE: $DEST_APK"
        echo "--------------------------------------------------"
        
        if [ "$APPEND_ONLY" = false ] && [ "$BUILD_WINDOWS" = false ] && [ "$BUILD_MSIX" = false ]; then
            echo "PROMPT: Do you want to proceed to the GitHub Draft phase? (y/n)"
            read -r TEST_CONFIRM
            
            if [ "$TEST_CONFIRM" != "y" ]; then
                echo "INFO: Build preserved in '$DIST_DIR/'. Run this script again when ready to publish."
                exit 0
            fi
        fi
    else
        echo "ERROR: Flutter build failed."
        exit 1
    fi
fi

if [ "$BUILD_WINDOWS" = true ] || [ "$BUILD_MSIX" = true ]; then
    echo "BUILD: Starting Windows Production Build..."
    flutter build windows --release "${GIPHY_DEFINE[@]}"

    if [ $? -eq 0 ]; then
        mkdir -p "$DIST_DIR"
        
        # Define paths
        SOURCE_PATH="build/windows/x64/runner/Release"
        
        BASE_NAME="meshtrax-windows-v$VERSION.zip"
        WIN_DEST_ZIP="$DIST_DIR/$BASE_NAME"
        WIN_DEST_SHA1="$DIST_DIR/$BASE_NAME.sha1"
        
        verify_release_engine "windows" "$SOURCE_PATH"
        if [ $? -ne 0 ]; then
            echo "ERROR: Aborting. Refusing to ship a broken Windows bundle."
            exit 1
        fi

        # The engine check above only proves the ENGINE is a release build.
        # v1.7.7 also shipped with no flserial.dll and no sqlite3.dll: the app
        # started, listed COM ports, and then told every USB user their
        # platform was unsupported. A missing native library never fails
        # `flutter build`, so it has to be checked before the zip.
        # Use the dart that ships beside the flutter on PATH, so the release
        # never dies on a missing standalone `dart`.
        DART_BIN="$(dirname "$(command -v flutter)")/dart"
        [ -x "$DART_BIN" ] || DART_BIN="dart"
        "$DART_BIN" run tool/verify_windows_bundle.dart --bundle "$SOURCE_PATH"
        if [ $? -ne 0 ]; then
            echo "ERROR: Aborting. Refusing to ship an incomplete Windows bundle."
            exit 1
        fi

        if [ "$BUILD_WINDOWS" = true ]; then
            zip_directory "$SOURCE_PATH" "$WIN_DEST_ZIP"
            if [ $? -ne 0 ]; then
                echo "ERROR: Zip file creation failed for Windows."
                exit 1
            fi

            if [ -f "$WIN_DEST_ZIP" ]; then
                echo "INFO: Generating SHA1 checksum..."
                sha1sum "$WIN_DEST_ZIP" | cut -d' ' -f1 > "$WIN_DEST_SHA1"
            else
                echo "ERROR: Zip file missing after creation attempt."
                exit 1
            fi
        fi

        echo "SUCCESS: Windows build complete."
        echo "LOCATION: Artifacts are in '$DIST_DIR/'"
        if [ "$BUILD_WINDOWS" = true ]; then
            echo "FILE: $WIN_DEST_ZIP"
        fi

        if [ "$BUILD_MSIX" = true ]; then
            # Store package: unsigned (the Store signs it), so it goes to the
            # Store (--msstore, or by hand) and is never attached to the GitHub release.
            if grep -q "PLACEHOLDER" pubspec.yaml; then
                echo "ERROR: msix_config in pubspec.yaml still has PLACEHOLDER identity values."
                echo "       Copy them from Partner Center > MeshTrax > Product identity."
                exit 1
            fi
            MSIX_NAME="meshtrax-v$VERSION"
            MSIX_DEST="$DIST_DIR/$MSIX_NAME.msix"
            "$DART_BIN" run msix:create --store --output-path "$DIST_DIR" --output-name "$MSIX_NAME"
            if [ $? -ne 0 ] || [ ! -f "$MSIX_DEST" ]; then
                echo "ERROR: MSIX packaging failed."
                exit 1
            fi
            if [ "$PUBLISH_MSSTORE" = true ]; then
                echo "FILE: $MSIX_DEST (Microsoft Store only, not GitHub)"
            else
                echo "FILE: $MSIX_DEST (upload to Partner Center, not GitHub)"
            fi
        fi

        if [ "$GITHUB_RELEASE" = true ] && [ "$APPEND_ONLY" = false ] && [ "$BUILD_LINUX" = false ]; then
            echo "PROMPT: Do you want to proceed to the GitHub Draft phase? (y/n)"
            read -r TEST_CONFIRM
            
            if [ "$TEST_CONFIRM" != "y" ]; then
                echo "INFO: Build preserved in '$DIST_DIR/'. Run this script again when ready to publish."
                exit 0
            fi
        fi
    else
        echo "ERROR: Flutter windows build failed."
        exit 1
    fi
fi

if [ "$BUILD_LINUX" = true ]; then
    if [ -z "$LINUX_ARCH" ]; then
        echo "ERROR: Unsupported Linux architecture '$(uname -m)'."
        exit 1
    fi

    echo "BUILD: Starting Linux Production Build ($LINUX_ARCH)..."
    flutter build linux --release "${GIPHY_DEFINE[@]}"
    
    if [ $? -eq 0 ]; then
        mkdir -p "$DIST_DIR"
        
        # Define paths
        SOURCE_PATH="build/linux/$LINUX_ARCH/release/bundle"
        BASE_NAME="meshtrax-linux-$LINUX_ARCH-v$VERSION.zip"
        LINUX_DEST_ZIP="$DIST_DIR/$BASE_NAME"
        LINUX_DEST_SHA1="$DIST_DIR/$BASE_NAME.sha1"
        
        verify_release_engine "linux" "$SOURCE_PATH"
        if [ $? -ne 0 ]; then
            echo "ERROR: Aborting. Refusing to ship a broken Linux bundle."
            exit 1
        fi

        zip_directory "$SOURCE_PATH" "$LINUX_DEST_ZIP"
        if [ $? -ne 0 ]; then
            echo "ERROR: Zip file creation failed for Linux."
            exit 1
        fi
        
        if [ -f "$LINUX_DEST_ZIP" ]; then
            echo "INFO: Generating SHA1 checksum..."
            sha1sum "$LINUX_DEST_ZIP" | cut -d' ' -f1 > "$LINUX_DEST_SHA1"
        else
            echo "ERROR: Zip file missing after creation attempt."
            exit 1
        fi
        
        echo "SUCCESS: Linux build complete."
        echo "LOCATION: Artifacts are in '$DIST_DIR/'"
        echo "FILE: $LINUX_DEST_ZIP"
        
        if [ "$APPEND_ONLY" = false ]; then
            echo "PROMPT: Do you want to proceed to the GitHub Draft phase? (y/n)"
            read -r TEST_CONFIRM
            
            if [ "$TEST_CONFIRM" != "y" ]; then
                echo "INFO: Build preserved in '$DIST_DIR/'. Run this script again when ready to publish."
                exit 0
            fi
        fi
    else
        echo "ERROR: Flutter linux build failed."
        exit 1
    fi
fi

# 7. Publishing Phase
if [ "$GITHUB_RELEASE" = false ]; then
    publish_stores
    exit $?
fi

# Gather files to upload
FILES_TO_UPLOAD=()
if [ "$BUILD_APK" = true ] && [ -f "$DEST_APK" ]; then
    FILES_TO_UPLOAD+=("$DEST_APK")
    if [ -f "$APK_DEST_SHA1" ]; then
        FILES_TO_UPLOAD+=("$APK_DEST_SHA1")
    fi
fi
if [ "$BUILD_WINDOWS" = true ] && [ -f "$WIN_DEST_ZIP" ]; then
    FILES_TO_UPLOAD+=("$WIN_DEST_ZIP")
    if [ -f "$WIN_DEST_SHA1" ]; then
        FILES_TO_UPLOAD+=("$WIN_DEST_SHA1")
    fi
fi
if [ "$BUILD_LINUX" = true ] && [ -f "$LINUX_DEST_ZIP" ]; then
    FILES_TO_UPLOAD+=("$LINUX_DEST_ZIP")
    if [ -f "$LINUX_DEST_SHA1" ]; then
        FILES_TO_UPLOAD+=("$LINUX_DEST_SHA1")
    fi
    # Beside the zips (on a drive, or in a download folder), the installer
    # needs no internet.
    FILES_TO_UPLOAD+=("install.sh")
fi

if [ ${#FILES_TO_UPLOAD[@]} -eq 0 ]; then
    echo "ERROR: No artifacts found to upload."
    exit 1
fi

if [ "$APPEND_ONLY" = true ]; then
    echo "PUBLISH: Appending artifacts to existing release v$VERSION on GitHub..."
    # --clobber replaces assets of the same name. Without it, re-uploading a
    # corrected artifact to an existing release fails outright.
    gh release upload "v$VERSION" "${FILES_TO_UPLOAD[@]}" --clobber
    
    if [ $? -eq 0 ]; then
        echo "SUCCESS: Upload complete!"
        publish_stores
        exit $?
    else
        echo "ERROR: Failed to upload artifacts."
        exit 1
    fi
    exit 0
fi

# The Draft Preview
echo "PREVIEW: Creating a DRAFT release on GitHub to preview notes..."

gh release create "v$VERSION" \
    "${FILES_TO_UPLOAD[@]}" \
    --title "Release v$VERSION" \
    --generate-notes \
    --draft

if [ $? -eq 0 ]; then
    echo "SUCCESS: Draft release created."
    echo "ACTION: Opening the draft in your browser for review..."
    gh release view "v$VERSION" --web
    
    echo "--------------------------------------------------"
    echo "PUBLISH: Does the draft and the artifact tests look correct? (y/n)"
    echo "  'y' - Publish officially (Push tag and make release public)"
    echo "  'n' - Abort (Delete draft and clean up)"
    read -r CONFIRM

    if [ "$CONFIRM" = "y" ]; then
        echo "PUBLISH: Pushing official tag v$VERSION to GitHub..."
        git tag -a "v$VERSION" -m "Release v$VERSION"
        git push origin "v$VERSION"
        
        echo "PUBLISH: Making the release public..."
        gh release edit "v$VERSION" --draft=false
        echo "SUCCESS: Release v$VERSION is now LIVE!"
        publish_stores || exit 1
    else
        echo "INFO: Deleting the draft release from GitHub..."
        gh release delete "v$VERSION" --yes
        echo "DONE: Release aborted, store uploads skipped. Artifacts remain in '$DIST_DIR/'."
    fi
else
    echo "ERROR: Failed to create draft release on GitHub."
    exit 1
fi