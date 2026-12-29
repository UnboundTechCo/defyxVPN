import com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

// Play's dedicated Android TV track only takes bundles that require
// android.software.leanback, and every bundle needs its own version code.
// Build that bundle with: flutter build appbundle -P tvBuild=true
val tvBuild = (project.findProperty("tvBuild") as String?)?.toBoolean() == true
val tvVersionCodeOffset = 1_000_000
// The GitHub APKs update themselves: they add REQUEST_INSTALL_PACKAGES and a
// FileProvider (src/sideload). Play bundles must never have them.
// Build them with: flutter build apk -P sideload=true
val sideloadBuild = (project.findProperty("sideload") as String?)?.toBoolean() == true
val dxcoreVersion = rootProject.file("../.github/dxcore.lock")
    .useLines { lines -> lines.first { it.startsWith("tag=") }.substringAfter('=') }

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "de.unboundtech.defyxvpn"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "29.0.13846066"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        applicationId = "de.unboundtech.defyxvpn"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode + if (tvBuild) tvVersionCodeOffset else 0
        versionName = flutter.versionName
        manifestPlaceholders["leanbackRequired"] = tvBuild.toString()
        buildConfigField("String", "DXCORE_VERSION", "\"$dxcoreVersion\"")
        buildConfigField("int", "BUILD_NUMBER", "${flutter.versionCode}")
    }

    buildFeatures { buildConfig = true }

    if (sideloadBuild) {
        sourceSets.getByName("release") {
            manifest.srcFile("src/sideload/AndroidManifest.xml")
            res.srcDirs("src/sideload/res")
        }
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        getByName("release") {
            configure<CrashlyticsExtension> {
                nativeSymbolUploadEnabled = true
            }
            // R8 shrinks and obfuscates the DEX; Play flags 0% obfuscation otherwise.
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig =
                if (keystorePropertiesFile.exists()) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_11)
    }
}

flutter { source = "../.." }

repositories {
    flatDir { dirs("libs") }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.4.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-crashlytics")
    // Native crashes (signals in the Flutter engine, plugins, the core's
    // non-Go code), on every Android version and with frames. Its handler is
    // installed at start-up, before DXcore loads: the Go runtime then keeps
    // its own faults and forwards only others to it.
    implementation("com.google.firebase:firebase-crashlytics-ndk")
    implementation("com.google.android.ump:user-messaging-platform:3.1.0")

    // Android TV support
    implementation("androidx.leanback:leanback:1.0.0")

    // DXcore-android.zip also carries DXcore-sources.jar; as a dependency its
    // .java files would be packaged into the APK as resources.
    implementation(fileTree(mapOf(
        "dir" to "libs",
        "include" to listOf("*.jar"),
        "exclude" to listOf("*-sources.jar"),
    )))
    implementation(files("libs/DXcore.aar"))

    implementation("androidx.activity:activity-ktx:1.7.2")
    implementation("androidx.core:core-ktx:1.17.0")
    // Web view proxy override, see AppProxy. Same version webview_flutter uses.
    implementation("androidx.webkit:webkit:1.15.0")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.7.3")

    testImplementation("junit:junit:4.13.2")
}
