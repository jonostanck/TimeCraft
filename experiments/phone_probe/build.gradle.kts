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
        versionCode = 3
        versionName = "0.3"
    }
}
kotlin { jvmToolchain(21) }
dependencies { testImplementation("junit:junit:4.13.2") }
