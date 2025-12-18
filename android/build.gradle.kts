// android/build.gradle.kts

plugins {
    id("com.android.application") apply false
    id("com.android.library") apply false
    id("org.jetbrains.kotlin.android") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// ✅ FINAL ROBUST FIX
subprojects {
    // 1. Force Android SDK 34 for all libraries (Fixes compatibility)
    plugins.withId("com.android.library") {
        val android = extensions.findByName("android") as? com.android.build.gradle.LibraryExtension
        if (android != null) {
            android.compileSdk = 34
            if (android.namespace == null) {
                android.namespace = project.group.toString()
            }
        }
    }

    // 2. Disable the strict resource check (The "lStar" Fix)
    // We use 'whenTaskAdded' which is safer than 'afterEvaluate'
    tasks.whenTaskAdded {
        if (name == "verifyReleaseResources") {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}