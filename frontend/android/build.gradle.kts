buildscript {
    // Corrected: Use double quotes for Kotlin version string
    val kotlin_version = "2.1.0"  // Update Kotlin version to a compatible one

    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        // Corrected: Apply the Kotlin plugin with the updated version
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version")  // Apply the updated Kotlin plugin
        // You can add other dependencies here if necessary
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app") // Ensuring the :app project is evaluated first
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)  // Clean task to delete build artifacts
}
plugins {
  // ...

  // Add the dependency for the Google services Gradle plugin
  id("com.google.gms.google-services") version "4.4.3" apply false

}