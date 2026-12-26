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
    if (project.name != "app") {
        tasks.matching {
            it.name == "extractDebugAnnotations" ||
                it.name == "extractProfileAnnotations" ||
                it.name == "extractReleaseAnnotations" ||
                it.name == "syncDebugLibJars" ||
                it.name == "syncProfileLibJars" ||
                it.name == "syncReleaseLibJars" ||
                it.name == "bundleDebugAar" ||
                it.name == "bundleProfileAar" ||
                it.name == "bundleReleaseAar"
        }.configureEach {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
