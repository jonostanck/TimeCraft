plugins { id("com.android.application") version "9.5.3" }

// Gradle's files stay in the project's tmp/ (git-ignored)
layout.buildDirectory = file("../../tmp/phone_probe/build")

android {
    namespace = "com.timecraft.probe"
    compileSdk = 36
    defaultConfig {
        applicationId = "com.timecraft.backupprobe" // the same as the quick app on the band
        minSdk = 29
        targetSdk = 36
        versionCode = 17
        versionName = "0.17"
    }
}
kotlin { jvmToolchain(21) }
dependencies {
    implementation("com.google.code.gson:gson:2.11.0") {
        exclude(group = "com.google.errorprone", module = "error_prone_annotations")
    }
    testImplementation("junit:junit:4.13.2")
}
