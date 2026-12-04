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
            // firebase/<session>/android/<starter|solution>/ -> android/gradle/libs.versions.toml
            from(files("../../../../android/gradle/libs.versions.toml"))
        }
    }
}

rootProject.name = "orders-fire"
include(":app")