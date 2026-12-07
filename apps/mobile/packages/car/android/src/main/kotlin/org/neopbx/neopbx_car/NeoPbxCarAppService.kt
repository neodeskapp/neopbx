package org.neopbx.neopbx_car

import android.content.pm.ApplicationInfo
import androidx.car.app.CarAppService
import androidx.car.app.Session
import androidx.car.app.validation.HostValidator

/**
 * Android for Cars [CarAppService] for the `androidx.car.app.category.CALLING`
 * category.
 *
 * Allows any host in debug builds (for Desktop Head Unit testing) and enforces
 * Google's allowlist in release builds.
 */
class NeoPbxCarAppService : CarAppService() {
    override fun createHostValidator(): HostValidator {
        return if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
            HostValidator.ALLOW_ALL_HOSTS_VALIDATOR
        } else {
            HostValidator.Builder(applicationContext)
                .addAllowedHosts(androidx.car.app.R.array.hosts_allowlist_sample)
                .build()
        }
    }

    override fun onCreateSession(): Session {
        return NeoPbxCarSession(CarDataStore.shared)
    }
}
