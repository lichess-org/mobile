import com.android.build.api.variant.FilterConfiguration.FilterType.ABI
import java.util.Properties
import java.io.FileInputStream
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val isFdroidBuild = providers.gradleProperty("isFdroidBuild").orNull == "true"

if (!isFdroidBuild) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "org.lichess.mobileV2"
    // compileSdk = flutter.compileSdkVersion
    // home_widget pulls in glance-appwidget and remote-creation-android, both of which
    // declare in their AAR metadata that all dependents (including the app) must compile
    // against SDK 37+. This cannot be suppressed — it is enforced by AGP at build time.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Flag required by flutter_local_notifications package
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        // Flag required by flutter_local_notifications package
        multiDexEnabled = true
        applicationId = "org.lichess.mobileV2"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = signingConfigs.getByName("release")
        }
        debug {
            applicationIdSuffix = ".debug"
        }
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_11
        // Keeps the parameter names in the classes jnigen reads (tool/jnigen.dart).
        javaParameters = true
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Replace UnifiedPush's tink dependency with tink-android to avoid duplicate classes.
    //
    // Unlike the documented workaround, this is scoped to the UnifiedPush connector to preserve
    // the app's normal dependency resolution.
    //
    // See https://pub.dev/packages/unifiedpush#the-build-fails-because-of-duplicate-classes
    components {
        withModule("org.unifiedpush.android:connector") {
            allVariants {
                withDependencies {
                    val tink = find { it.group == "com.google.crypto.tink" && it.name == "tink" }
                    if (tink != null) {
                        val version = tink.versionConstraint.requiredVersion
                        remove(tink)
                        add("com.google.crypto.tink:tink-android:$version")
                    }
                }
            }
        }
    }
    // Dependency required by flutter_local_notifications package
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.core:core-splashscreen:1.0.1")
    // WebSocket connections (lib/src/network/ok_http_web_socket.dart)
    implementation("com.squareup.okhttp3:okhttp:5.5.1")
}

if (isFdroidBuild) {
    project.ext.set("force-version-code-ignoring-abi", "true")
    val abiCodes = mapOf("x86_64" to 1, "armeabi-v7a" to 2, "arm64-v8a" to 3)
    androidComponents {
        onVariants { variant ->
            variant.outputs.forEach { output ->
                val abi = output.filters.find { it.filterType == ABI }?.identifier
                abiCodes[abi]?.let { abiCode ->
                    output.versionCode.set(output.versionCode.get() * 100 + abiCode)
                }
            }
        }
    }
}
