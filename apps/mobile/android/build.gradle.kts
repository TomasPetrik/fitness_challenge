allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Flutter tools read APK/AAB from <pubspec-dir>/build/app/outputs/…
val flutterBuildRoot =
    rootProject.layout.projectDirectory.dir("../build")
rootProject.layout.buildDirectory.value(flutterBuildRoot)

subprojects {
    project.layout.buildDirectory.value(flutterBuildRoot.dir(project.name))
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