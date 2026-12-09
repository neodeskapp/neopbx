package org.neopbx.neopbx_car

import androidx.car.app.CarAppService
import androidx.car.app.Session
import androidx.car.app.validation.HostValidator

/**
 * Android for Cars [CarAppService] for the `androidx.car.app.category.CALLING`
 * category.
 *
 * Only the hosts on the Car App Library's allowlist may bind it, in debug builds too: Android
 * Auto (which the Desktop Head Unit also goes through) and Android Automotive's template host.
 * Another app on the phone posing as a car could otherwise send the session call intents and
 * make the phone system call any number (#980).
 */
class NeoPbxCarAppService : CarAppService() {
    override fun createHostValidator(): HostValidator =
        HostValidator.Builder(applicationContext)
            .addAllowedHosts(androidx.car.app.R.array.hosts_allowlist_sample)
            .build()

    override fun onCreateSession(): Session {
        return NeoPbxCarSession(CarDataStore.shared)
    }
}
