// Define the Kotlin version property globally using 'val'
val kotlin_version = "1.9.20" 
val agp_version = "8.2.0"
val google_services_version = "4.4.0"

buildscript {
    // Define the Kotlin version property globally using 'val'
    val kotlin_version = "1.9.20" 
    val agp_version = "8.2.0"
    val google_services_version = "4.4.0"
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Use parentheses and double quotes for Kotlin DSL dependencies
        classpath("com.android.tools.build:gradle:$agp_version")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version")
        
        // Required for Firebase/Google Services
        classpath("com.google.gms:google-services:$google_services_version")
    }
}

// Ensure repositories are defined for all projects
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Custom Build Directory Definition (as provided in your query)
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

// Use the correct Kotlin syntax for the clean task, ensuring the Delete class is imported
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}