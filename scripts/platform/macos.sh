#!/bin/bash

import_developer_id_certificate() {
    local temp="${RUNNER_TEMP:-${TMPDIR:-/tmp}}"
    local keychain="$temp/defyx-developer-id.keychain-db"
    local p12="$temp/defyx-developer-id.p12"
    local keychains identity
    printf '%s' "$MACOS_DEVELOPER_ID_CERTIFICATE_BASE64" | base64 -D > "$p12"
    security create-keychain -p "" "$keychain"
    security import "$p12" -k "$keychain" -P "${MACOS_DEVELOPER_ID_CERTIFICATE_PASSWORD:-}" \
        -T /usr/bin/codesign -T /usr/bin/productsign
    keychains=$(security list-keychains -d user | tr -d '"')
    security list-keychains -d user -s "$keychain" $keychains
    identity=$(security find-identity -v -p codesigning "$keychain" |
        awk -F'"' '/Developer ID Application:/ {print $2; exit}')
    if [ -z "$identity" ]; then
        echo -e "${RED}❌ Developer ID Application certificate not found${NC}" >&2
        return 1
    fi
    echo "$identity"
}

notarize_macos_dmg() {
    local dmg_path=$1
    if [ -z "${APPLE_ID:-}" ] || [ -z "${APPLE_APP_SPECIFIC_PASSWORD:-}" ] || [ -z "${APPLE_TEAM_ID:-}" ]; then
        echo -e "${YELLOW}⚠️  Notarization secrets missing; DMG is not notarized${NC}"
        return 0
    fi
    xcrun notarytool submit "$dmg_path" --apple-id "$APPLE_ID" \
        --password "$APPLE_APP_SPECIFIC_PASSWORD" --team-id "$APPLE_TEAM_ID" --wait || {
        echo -e "${RED}❌ macOS DMG notarization failed${NC}"
        return 1
    }
    xcrun stapler staple "$dmg_path" || return 1
}

# TestFlight and the Mac App Store take the same upload, so both build types
# end in one signed .pkg in build/macos/pkg. Upload it with Transporter.
# The `github` build type builds a direct-distribution .dmg instead.
build_macos_dmg() {
    local macos_dir="$PROJECT_ROOT/macos"
    local archive_path="$PROJECT_ROOT/build/macos/dmg/Runner.xcarchive"
    local dmg_dir="$PROJECT_ROOT/build/macos/dmg"
    local dmg_path="$dmg_dir/DefyxVPN-macOS.dmg"
    local app

    rm -rf "$archive_path" "$dmg_path"
    mkdir -p "$dmg_dir"
    xcodebuild \
        -workspace "$macos_dir/Runner.xcworkspace" \
        -scheme Runner \
        -configuration Release \
        -archivePath "$archive_path" \
        ARCHS=arm64 \
        ONLY_ACTIVE_ARCH=NO \
        CODE_SIGNING_ALLOWED=NO \
        CODE_SIGNING_REQUIRED=NO \
        CODE_SIGN_IDENTITY=- \
        archive || {
        echo -e "${RED}❌ macOS DMG archive failed${NC}"
        return 1
    }

    app=$(find "$archive_path/Products/Applications" -type d -name '*.app' -print -quit)
    if [ -z "$app" ]; then
        echo -e "${RED}❌ macOS DMG archive has no .app${NC}"
        return 1
    fi

    local identity=""
    if [ -n "${MACOS_DEVELOPER_ID_CERTIFICATE_BASE64:-}" ]; then
        identity=$(import_developer_id_certificate) || return 1
        codesign --deep --force --options runtime --timestamp \
            --sign "$identity" "$app" || {
            echo -e "${RED}❌ Developer ID app signing failed${NC}"
            return 1
        }
        codesign --verify --deep --strict "$app" || return 1
    else
        echo -e "${YELLOW}⚠️  No Developer ID certificate secret; building unsigned DMG${NC}"
    fi

    hdiutil create -volname Defyx -srcfolder "$app" -ov -format UDZO \
        "$dmg_path" || {
        echo -e "${RED}❌ macOS DMG creation failed${NC}"
        return 1
    }
    if [ -n "$identity" ]; then
        codesign --force --timestamp --sign "$identity" "$dmg_path" || {
            echo -e "${RED}❌ Developer ID DMG signing failed${NC}"
            return 1
        }
        codesign --verify --strict "$dmg_path" || return 1
        notarize_macos_dmg "$dmg_path"
    fi
    echo -e "${GREEN}✅ macOS DMG: $dmg_path${NC}"
}

build_macos() {
    local build_type=$1
    echo -e "${BLUE}💻 Building macOS for $build_type...${NC}"

    if [ "$build_type" != "testFlight" ] && [ "$build_type" != "appStore" ] && [ "$build_type" != "github" ]; then
        echo -e "${RED}❌ Invalid macOS build type${NC}"
        exit 1
    fi
    update_build_type "$build_type"

    flutter clean
    flutter pub get

    # Writes the Flutter settings and pods the archive needs, without building
    # the app twice.
    flutter build macos --release --config-only

    if [ "$build_type" = "github" ]; then
        build_macos_dmg
        return
    fi

    local macos_dir="$PROJECT_ROOT/macos"
    local archive_path="$PROJECT_ROOT/build/macos/archive/Runner.xcarchive"
    local export_path="$PROJECT_ROOT/build/macos/pkg"
    local export_options="$PROJECT_ROOT/build/macos/ExportOptions.plist"
    local team_id
    team_id=$(grep -m1 -oE 'DEVELOPMENT_TEAM = [A-Z0-9]+' "$macos_dir/Runner.xcodeproj/project.pbxproj" | awk '{print $3}')

    # CI installs the Mac App Store profiles and names them in
    # MACOS_APP_PROFILE, MACOS_TUNNEL_PROFILE and MACOS_CONTROLS_PROFILE,
    # which the Release settings of the app, the tunnel and the Control
    # Center control read. A Mac with a signed-in Xcode account signs
    # automatically instead.
    local archive_signing export_signing
    if [ -n "${MACOS_APP_PROFILE:-}" ] && [ -n "${MACOS_TUNNEL_PROFILE:-}" ] && [ -n "${MACOS_CONTROLS_PROFILE:-}" ]; then
        echo -e "${BLUE}🔏 Signing with profiles \"$MACOS_APP_PROFILE\", \"$MACOS_TUNNEL_PROFILE\" and \"$MACOS_CONTROLS_PROFILE\"${NC}"
        archive_signing=(
            CODE_SIGN_STYLE=Manual
            "CODE_SIGN_IDENTITY=Apple Distribution"
            "MACOS_APP_PROFILE=$MACOS_APP_PROFILE"
            "MACOS_TUNNEL_PROFILE=$MACOS_TUNNEL_PROFILE"
            "MACOS_CONTROLS_PROFILE=$MACOS_CONTROLS_PROFILE"
        )
        export_signing="	<key>signingStyle</key>
	<string>manual</string>
	<key>signingCertificate</key>
	<string>Apple Distribution</string>
	<key>installerSigningCertificate</key>
	<string>3rd Party Mac Developer Installer</string>
	<key>provisioningProfiles</key>
	<dict>
		<key>de.unboundtech.defyxvpn</key>
		<string>$MACOS_APP_PROFILE</string>
		<key>de.unboundtech.defyxvpn.PacketTunnel</key>
		<string>$MACOS_TUNNEL_PROFILE</string>
		<key>de.unboundtech.defyxvpn.Controls</key>
		<string>$MACOS_CONTROLS_PROFILE</string>
	</dict>"
    else
        archive_signing=(-allowProvisioningUpdates)
        export_signing="	<key>signingStyle</key>
	<string>automatic</string>"
    fi

    xcodebuild \
        -workspace "$macos_dir/Runner.xcworkspace" \
        -scheme Runner \
        -configuration Release \
        -archivePath "$archive_path" \
        "${archive_signing[@]}" \
        archive || {
        echo -e "${RED}❌ macOS archive failed${NC}"
        return 1
    }

    mkdir -p "$(dirname "$export_options")"
    cat > "$export_options" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>destination</key>
	<string>export</string>
	<key>teamID</key>
	<string>$team_id</string>
$export_signing
</dict>
</plist>
EOF

    local export_flags=()
    if [ "${archive_signing[0]}" = "-allowProvisioningUpdates" ]; then
        export_flags=(-allowProvisioningUpdates)
    fi

    xcodebuild \
        -exportArchive \
        -archivePath "$archive_path" \
        -exportPath "$export_path" \
        -exportOptionsPlist "$export_options" \
        ${export_flags[@]+"${export_flags[@]}"} || {
        echo -e "${RED}❌ macOS export failed${NC}"
        return 1
    }

    echo -e "${GREEN}✅ macOS package: $export_path${NC}"

    upload_macos_dsyms "$archive_path"
}

upload_macos_dsyms() {
    local archive_path=$1
    local dsym_dir="$archive_path/dSYMs"
    local upload_script="$PROJECT_ROOT/macos/Pods/FirebaseCrashlytics/upload-symbols"
    local google_service="$PROJECT_ROOT/macos/Runner/GoogleService-Info.plist"

    echo -e "${BLUE}[POST-BUILD] Checking for macOS dSYMs to upload...${NC}"

    if [ ! -d "$dsym_dir" ]; then
        echo -e "${YELLOW}⚠️  dSYM directory not found: $dsym_dir${NC}"
        return 0
    fi

    if [ ! -f "$upload_script" ]; then
        echo -e "${YELLOW}⚠️  Firebase upload-symbols script not found${NC}"
        return 0
    fi

    echo -e "${CYAN}📤 Uploading macOS dSYMs to Firebase Crashlytics...${NC}"

    if "$upload_script" -gsp "$google_service" -p mac "$dsym_dir"; then
        echo -e "${GREEN}✅ dSYM upload successful${NC}"
    else
        echo -e "${YELLOW}⚠️  dSYM upload failed with exit code: $?${NC}"
    fi
}
