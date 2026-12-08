package org.neopbx.telecom

import java.io.File
import kotlin.test.Test
import kotlin.test.assertTrue

/**
 * A build with Firebase uses src/fcm/AndroidManifest.xml in place of the main one (see
 * build.gradle.kts), so it must keep every line of the main manifest: a permission or a
 * foreground service type missing there breaks calls only in a self-built app with push.
 */
class ManifestsTest {
    @Test
    fun theFirebaseManifestKeepsEverythingOfTheMainOne() {
        val main = File("src/main/AndroidManifest.xml").readLines().map { it.trim() }.filter { it.isNotEmpty() }
        val fcm = File("src/fcm/AndroidManifest.xml").readLines().map { it.trim() }.toSet()
        val missing = main.filterNot { it in fcm }
        assertTrue(missing.isEmpty(), "src/fcm/AndroidManifest.xml lacks: $missing")
        assertTrue(fcm.any { it.contains("TelecomFirebaseMessagingService") })
    }
}
