package org.neopbx.telecom

import android.app.UiModeManager
import android.content.Context
import android.content.res.Configuration
import android.media.AudioAttributes
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.annotation.RequiresApi

/**
 * Manages voice call audio focus and communication audio routes (API 31+ communication device API
 * with API 28-30 AudioManager device fallback).
 */
class AndroidAudioRouter(context: Context) : AudioRouterPort {
    private val appContext = context.applicationContext
    private val audioManager = appContext.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val uiModeManager = appContext.getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private val focusLock = Any()

    @Volatile
    private var onRoutesChanged: ((List<WireAudioRoute>, WireAudioRoute?) -> Unit)? = null
    @Volatile
    private var onAudioFocusChanged: ((Boolean) -> Unit)? = null
    private var focusRequest: AudioFocusRequest? = null
    @Volatile
    private var legacySelectedRouteId: String? = null

    private val audioDeviceCallback = object : AudioDeviceCallback() {
        override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) {
            notifyRoutesChanged()
        }

        override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) {
            notifyRoutesChanged()
        }
    }

    init {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            registerApi31CommunicationListener()
        }
        audioManager.registerAudioDeviceCallback(audioDeviceCallback, mainHandler)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun registerApi31CommunicationListener() {
        audioManager.addOnCommunicationDeviceChangedListener(
            appContext.mainExecutor,
            AudioManager.OnCommunicationDeviceChangedListener {
                notifyRoutesChanged()
            },
        )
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
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT -> {
                        audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
                        onAudioFocusChanged?.invoke(true)
                    }
                    AudioManager.AUDIOFOCUS_LOSS,
                    AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> onAudioFocusChanged?.invoke(false)
                }
            }
            .build()

        val result = synchronized(focusLock) {
            focusRequest?.let { previous ->
                audioManager.abandonAudioFocusRequest(previous)
            }
            focusRequest = request
            audioManager.requestAudioFocus(request)
        }
        if (result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
            audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
            return true
        }
        return false
    }

    override fun abandonAudioFocus() {
        synchronized(focusLock) {
            focusRequest?.let { request ->
                audioManager.abandonAudioFocusRequest(request)
            }
            focusRequest = null
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            clearApi31CommunicationDevice()
        } else {
            clearLegacyRouting()
        }
        audioManager.mode = AudioManager.MODE_NORMAL
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun clearApi31CommunicationDevice() {
        audioManager.clearCommunicationDevice()
    }

    override fun getAvailableRoutes(): List<WireAudioRoute> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getAvailableRoutesApi31()
        } else {
            getAvailableRoutesLegacy()
        }
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun getAvailableRoutesApi31(): List<WireAudioRoute> {
        val devices = audioManager.availableCommunicationDevices
        val activeDevice = audioManager.communicationDevice
        return buildRouteList(devices, activeDeviceId = activeDevice?.id?.toString())
    }

    private fun getAvailableRoutesLegacy(): List<WireAudioRoute> {
        val devices = audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS).filter { device ->
            mapDeviceType(device.type, inCarMode = false) != WireAudioRouteType.UNKNOWN ||
                device.type == AudioDeviceInfo.TYPE_BUS
        }
        return buildRouteList(devices, activeDeviceId = legacySelectedRouteId)
    }

    private fun buildRouteList(
        devices: List<AudioDeviceInfo>,
        activeDeviceId: String?,
    ): List<WireAudioRoute> {
        val inCarMode = isCarMode()
        val routes = ArrayList<WireAudioRoute>(devices.size)
        for (device in devices) {
            val routeType = mapDeviceType(device.type, inCarMode)
            val routeId = device.id.toString()
            val name = routeNameFor(device, routeType)
            val isCurrent = activeDeviceId == routeId
            routes.add(
                WireAudioRoute(
                    id = routeId,
                    name = name,
                    type = routeType,
                    isCurrent = isCurrent,
                ),
            )
        }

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
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            selectRouteApi31(routeId)
        } else {
            selectRouteLegacy(routeId)
        }
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun selectRouteApi31(routeId: String): Boolean {
        val devices = audioManager.availableCommunicationDevices
        val inCarMode = isCarMode()
        val match = devices.firstOrNull { it.id.toString() == routeId }
            ?: devices.firstOrNull {
                mapDeviceType(it.type, inCarMode).name.equals(routeId, ignoreCase = true)
            }
            ?: return false

        val applied = try {
            audioManager.setCommunicationDevice(match)
        } catch (_: IllegalArgumentException) {
            false
        }
        if (applied) {
            notifyRoutesChanged()
        }
        return applied
    }

    @Suppress("DEPRECATION")
    private fun selectRouteLegacy(routeId: String): Boolean {
        val routes = getAvailableRoutesLegacy()
        val match = routes.firstOrNull { it.id == routeId }
            ?: routes.firstOrNull { it.type.name.equals(routeId, ignoreCase = true) }
            ?: return false

        when (match.type) {
            WireAudioRouteType.SPEAKER -> {
                audioManager.stopBluetoothSco()
                audioManager.isBluetoothScoOn = false
                audioManager.isSpeakerphoneOn = true
            }
            WireAudioRouteType.BLUETOOTH, WireAudioRouteType.CAR -> {
                audioManager.isSpeakerphoneOn = false
                audioManager.startBluetoothSco()
                audioManager.isBluetoothScoOn = true
            }
            WireAudioRouteType.EARPIECE,
            WireAudioRouteType.WIRED,
            WireAudioRouteType.UNKNOWN -> {
                audioManager.stopBluetoothSco()
                audioManager.isBluetoothScoOn = false
                audioManager.isSpeakerphoneOn = false
            }
        }
        legacySelectedRouteId = match.id
        notifyRoutesChanged()
        return true
    }

    @Suppress("DEPRECATION")
    private fun clearLegacyRouting() {
        legacySelectedRouteId = null
        audioManager.stopBluetoothSco()
        audioManager.isBluetoothScoOn = false
        audioManager.isSpeakerphoneOn = false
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
