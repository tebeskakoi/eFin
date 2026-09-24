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
    afterEvaluate {
        extensions.findByType<com.android.build.gradle.LibraryExtension>()?.apply {
            if (namespace.isNullOrEmpty()) {
                namespace = group.toString().replace(":", ".")
            }
            compileSdk = 36
        }
        extensions.findByType<com.android.build.gradle.AppExtension>()?.apply {
            if (namespace.isNullOrEmpty()) {
                namespace = group.toString()
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
