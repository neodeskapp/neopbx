package org.neopbx.telecom

import android.app.UiModeManager
import android.content.Context
import android.content.res.Configuration
import android.media.AudioAttributes
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Handler
import android.os.Looper

/**
 * Manages voice call audio focus and communication audio routes through Android's API 31+
 * AudioManager communication device API.
 */
class AndroidAudioRouter(context: Context) : AudioRouterPort {
    private val appContext = context.applicationContext
    private val audioManager = appContext.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val uiModeManager = appContext.getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
    private val mainHandler = Handler(Looper.getMainLooper())

    private var onRoutesChanged: ((List<WireAudioRoute>, WireAudioRoute?) -> Unit)? = null
    private var onAudioFocusChanged: ((Boolean) -> Unit)? = null
    private var focusRequest: AudioFocusRequest? = null

    private val communicationDeviceListener =
        AudioManager.OnCommunicationDeviceChangedListener {
            notifyRoutesChanged()
        }

    private val audioDeviceCallback = object : AudioDeviceCallback() {
        override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) {
            notifyRoutesChanged()
        }

        override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) {
            notifyRoutesChanged()
        }
    }

    init {
        audioManager.addOnCommunicationDeviceChangedListener(
            appContext.mainExecutor,
            communicationDeviceListener,
        )
        audioManager.registerAudioDeviceCallback(audioDeviceCallback, mainHandler)
    }

    override fun setOnRoutesChanged(listener: (List<WireAudioRoute>, WireAudioRoute?) -> Unit) {
        onRoutesChanged = listener
    }

    override fun setOnAudioFocusChanged(listener: (Boolean) -> Unit) {
        onAudioFocusChanged = listener
    }

    override fun acquireAudioFocus(): Boolean {
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

        val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
            .setAudioAttributes(attributes)
            .setAcceptsDelayedFocusGain(false)
            .setOnAudioFocusChangeListener { focusChange ->
                when (focusChange) {
                    AudioManager.AUDIOFOCUS_GAIN,
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT -> onAudioFocusChanged?.invoke(true)
                    AudioManager.AUDIOFOCUS_LOSS,
                    AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> onAudioFocusChanged?.invoke(false)
                }
            }
            .build()

        focusRequest = request
        val result = audioManager.requestAudioFocus(request)
        if (result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
            audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
            return true
        }
        return false
    }

    override fun abandonAudioFocus() {
        focusRequest?.let { request ->
            audioManager.abandonAudioFocusRequest(request)
        }
        focusRequest = null
        audioManager.clearCommunicationDevice()
        audioManager.mode = AudioManager.MODE_NORMAL
    }

    override fun getAvailableRoutes(): List<WireAudioRoute> {
        val devices = audioManager.availableCommunicationDevices
        val activeDevice = audioManager.communicationDevice
        val inCarMode = isCarMode()

        val routes = ArrayList<WireAudioRoute>(devices.size)
        for (device in devices) {
            val routeType = mapDeviceType(device.type, inCarMode)
            val routeId = device.id.toString()
            val name = routeNameFor(device, routeType)
            val isCurrent = activeDevice?.id == device.id
            routes.add(
                WireAudioRoute(
                    id = routeId,
                    name = name,
                    type = routeType,
                    isCurrent = isCurrent,
                ),
            )
        }

        // On emulators with no active communication device explicitly pinned yet, mark default.
        if (routes.isNotEmpty() && routes.none { it.isCurrent }) {
            val defaultIndex = routes.indexOfFirst { it.type == WireAudioRouteType.EARPIECE }
                .takeIf { it >= 0 }
                ?: routes.indexOfFirst { it.type == WireAudioRouteType.SPEAKER }
                    .takeIf { it >= 0 }
                ?: 0
            val defaultRoute = routes[defaultIndex]
            routes[defaultIndex] = defaultRoute.copy(isCurrent = true)
        }

        return routes
    }

    override fun getCurrentRoute(): WireAudioRoute? {
        return getAvailableRoutes().firstOrNull { it.isCurrent }
    }

    override fun selectRoute(routeId: String): Boolean {
        val devices = audioManager.availableCommunicationDevices
        val inCarMode = isCarMode()
        val match = devices.firstOrNull { it.id.toString() == routeId }
            ?: devices.firstOrNull {
                mapDeviceType(it.type, inCarMode).name.equals(routeId, ignoreCase = true)
            }
            ?: return false

        val applied = audioManager.setCommunicationDevice(match)
        if (applied) {
            notifyRoutesChanged()
        }
        return applied
    }

    private fun isCarMode(): Boolean {
        return uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_CAR
    }

    private fun notifyRoutesChanged() {
        val routes = getAvailableRoutes()
        val current = routes.firstOrNull { it.isCurrent }
        onRoutesChanged?.invoke(routes, current)
    }

    companion object {
        fun mapDeviceType(deviceType: Int, inCarMode: Boolean): WireAudioRouteType {
            return when (deviceType) {
                AudioDeviceInfo.TYPE_BUILTIN_EARPIECE -> WireAudioRouteType.EARPIECE
                AudioDeviceInfo.TYPE_BUILTIN_SPEAKER -> WireAudioRouteType.SPEAKER
                AudioDeviceInfo.TYPE_BUS -> WireAudioRouteType.CAR
                AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
                AudioDeviceInfo.TYPE_BLE_HEADSET,
                AudioDeviceInfo.TYPE_HEARING_AID ->
                    if (inCarMode) WireAudioRouteType.CAR else WireAudioRouteType.BLUETOOTH
                AudioDeviceInfo.TYPE_WIRED_HEADSET,
                AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
                AudioDeviceInfo.TYPE_USB_HEADSET,
                AudioDeviceInfo.TYPE_USB_DEVICE ->
                    if (inCarMode) WireAudioRouteType.CAR else WireAudioRouteType.WIRED
                else -> if (inCarMode) WireAudioRouteType.CAR else WireAudioRouteType.UNKNOWN
            }
        }

        private fun routeNameFor(device: AudioDeviceInfo, type: WireAudioRouteType): String {
            val product = device.productName?.toString()?.trim()
            return when (type) {
                WireAudioRouteType.EARPIECE -> "Earpiece"
                WireAudioRouteType.SPEAKER -> "Speaker"
                WireAudioRouteType.BLUETOOTH ->
                    if (!product.isNullOrEmpty()) product else "Bluetooth"
                WireAudioRouteType.WIRED ->
                    if (!product.isNullOrEmpty()) product else "Wired headset"
                WireAudioRouteType.CAR ->
                    if (!product.isNullOrEmpty()) product else "Car audio"
                WireAudioRouteType.UNKNOWN ->
                    if (!product.isNullOrEmpty()) product else "Audio device"
            }
        }
    }
}
