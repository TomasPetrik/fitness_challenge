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
    val subproject = this
    pluginManager.withPlugin("com.android.library") {
        // universal_ble's build script uses the kotlin {} compiler block
        // without applying the Kotlin plugin itself.
        if (
            subproject.name == "universal_ble" &&
            !subproject.pluginManager.hasPlugin("org.jetbrains.kotlin.android")
        ) {
            subproject.pluginManager.apply("org.jetbrains.kotlin.android")
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
