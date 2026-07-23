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

// Some older plugins (e.g. isar_flutter_libs 3.1.0) were built against AGP 7 and
// need two fixes to work with AGP 8+ and a modern release build:
//   1. They declare their package only in AndroidManifest.xml, which AGP 8+
//      rejects with "Namespace not specified" — backfill a namespace.
//   2. They hardcode an old compileSdk (isar uses 30) while their transitive
//      AndroidX dependencies reference API 31+ resources (android:attr/lStar).
//      That makes `verifyReleaseResources` fail during `flutter build --release`,
//      so bump any module below API 34 up to 34.
// Reflection avoids needing the AGP types on the root build script's classpath.
subprojects {
    val patchOldAndroidPlugin = {
        val androidExtension = extensions.findByName("android")
        if (androidExtension != null) {
            val getNamespace = androidExtension.javaClass.getMethod("getNamespace")
            if (getNamespace.invoke(androidExtension) == null) {
                androidExtension.javaClass
                    .getMethod("setNamespace", String::class.java)
                    .invoke(androidExtension, project.group.toString())
            }

            val currentApi = (androidExtension.javaClass
                .getMethod("getCompileSdkVersion")
                .invoke(androidExtension) as String?)
                ?.substringAfterLast('-')
                ?.toIntOrNull() ?: 0
            if (currentApi < 34) {
                androidExtension.javaClass
                    .getMethod("compileSdkVersion", Int::class.javaPrimitiveType)
                    .invoke(androidExtension, 34)
            }
        }
    }
    // A sibling `evaluationDependsOn(":app")` can force some projects to evaluate
    // early, so run the fix immediately if that already happened, otherwise defer.
    if (state.executed) patchOldAndroidPlugin() else afterEvaluate { patchOldAndroidPlugin() }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
