pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        maven("https://maven-central.storage-download.googleapis.com/maven2/") { name = "MavenCentralGoogleMirror" }
    }
}

// Fallback: Google's official Maven Central mirror. Keep this declaration after pluginManagement:
// Gradle requires pluginManagement to be the first statement in a settings script.
val mavenCentralGoogleMirror = "https://maven-central.storage-download.googleapis.com/maven2/"

dependencyResolutionManagement {
    // Only first-party / well-known repositories; no dynamic or untrusted repos.
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven(mavenCentralGoogleMirror) { name = "MavenCentralGoogleMirror" }
    }
}
rootProject.name = "TarangFX"
include(":app")
