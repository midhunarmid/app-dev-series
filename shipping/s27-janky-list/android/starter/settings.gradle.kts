// Shared by every Android project in this repo (copied in by tools/sync-android-common.ps1).
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
    versionCatalogs {
        create("libs") {
            // android/<session>/<starter|solution>/ -> android/gradle/libs.versions.toml
            from(files("../../../../android/gradle/libs.versions.toml"))
        }
    }
}

rootProject.name = "orders"
include(":app")
