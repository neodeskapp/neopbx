package org.neopbx.telecom

import android.os.Build
import android.os.OutcomeReceiver
import android.telecom.CallAudioState
import android.telecom.CallEndpoint
import android.telecom.CallEndpointException
import androidx.annotation.RequiresApi

/**
 * The call's audio routes as Android Telecom reports them for our self-managed connections.
 *
 * While Telecom holds a call, Telecom owns the audio mode, audio focus and the communication
 * device. A route the app sets with AudioManager.setCommunicationDevice is not the route of the
 * call: Telecom's own route wins and the app would show a route the phone does not use. So the
 * routes come from Connection.onAvailableCallEndpointsChanged and onCallEndpointChanged (Android
 * 14 and later) or onCallAudioStateChanged (Android 9 to 13), and a change is asked of Telecom
 * with Connection.requestCallEndpointChange or Connection.setAudioRoute. The route the app shows
 * changes only when Telecom reports it.
 */
object TelecomAudioRoutes {
    /** One route as the connection callbacks report it, free of Android types for tests. */
    data class Endpoint(val id: String, val type: WireAudioRouteType, val name: String)

    private val lock = Any()
    private var routes: List<Endpoint> = emptyList()
    private var currentId: String? = null
    private var reporter: TelecomCallConnection? = null
    private var endpoints: Map<String, Any> = emptyMap()

    /** Routes and the current one, or null while no Telecom connection reported any. */
    fun snapshot(): Pair<List<WireAudioRoute>, WireAudioRoute?>? = synchronized(lock) {
        if (reporter == null || routes.isEmpty()) return null
        toWire(routes, currentId)
    }

    fun clearIfReporter(connection: TelecomCallConnection) {
        synchronized(lock) {
            if (reporter !== connection) return
            reporter = null
            routes = emptyList()
            currentId = null
            endpoints = emptyMap()
        }
    }

    internal fun update(
        connection: TelecomCallConnection,
        newRoutes: List<Endpoint>?,
        newCurrentId: String?,
        nativeEndpoints: Map<String, Any>? = null,
    ): Pair<List<WireAudioRoute>, WireAudioRoute?>? = synchronized(lock) {
        reporter = connection
        if (newRoutes != null) routes = newRoutes
        if (nativeEndpoints != null) endpoints = nativeEndpoints
        if (newCurrentId != null) currentId = newCurrentId
        if (routes.isEmpty()) null else toWire(routes, currentId)
    }

    /**
     * Asks Telecom for the route [routeId] (an id from [snapshot] or a route type name such as
     * "speaker"). Returns null when no Telecom connection carries the call's audio, false when
     * the route is unknown and true when Telecom was asked.
     */
    fun request(routeId: String): Boolean? {
        val connection: TelecomCallConnection
        val target: Endpoint
        val native: Any?
        synchronized(lock) {
            connection = reporter ?: return null
            if (routes.isEmpty()) return null
            target = resolve(routes, routeId) ?: return false
            native = endpoints[target.id]
        }
        CallDiagnostics.record("route_request", "type=${target.type.name.lowercase()}")
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE && native != null) {
            requestEndpoint(connection, native)
        } else {
            requestLegacy(connection, target)
        }
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun requestEndpoint(connection: TelecomCallConnection, native: Any): Boolean {
        val endpoint = native as? CallEndpoint ?: return false
        connection.requestCallEndpointChange(
            endpoint,
            connection.mainExecutor(),
            object : OutcomeReceiver<Void, CallEndpointException> {
                override fun onResult(result: Void?) {
                    CallDiagnostics.record("route_request_done", "")
                }

                override fun onError(error: CallEndpointException) {
                    CallDiagnostics.record("route_request_failed", "code=${error.code}")
                }
            },
        )
        return true
    }

    @Suppress("DEPRECATION")
    private fun requestLegacy(connection: TelecomCallConnection, target: Endpoint): Boolean {
        val route = legacyRouteFor(target.id) ?: return false
        if (target.id.startsWith(BT_PREFIX)) {
            val device = connection.bluetoothDeviceFor(target.id.removePrefix(BT_PREFIX))
            if (device != null) {
                connection.requestBluetoothAudio(device)
                return true
            }
        }
        connection.setAudioRoute(route)
        return true
    }

    // --- Pure mapping, unit tested ---

    const val ROUTE_PREFIX = "route:"
    const val BT_PREFIX = "bt:"
    const val ENDPOINT_PREFIX = "ep:"

    fun toWire(routes: List<Endpoint>, currentId: String?): Pair<List<WireAudioRoute>, WireAudioRoute?> {
        val effectiveCurrent = currentId?.takeIf { id -> routes.any { it.id == id } }
        val wire = routes.map { WireAudioRoute(it.id, it.name, it.type, it.id == effectiveCurrent) }
        return wire to wire.firstOrNull { it.isCurrent }
    }

    fun resolve(routes: List<Endpoint>, routeId: String): Endpoint? {
        return routes.firstOrNull { it.id == routeId }
            ?: routes.firstOrNull { it.type.name.equals(routeId, ignoreCase = true) }
    }

    /** Routes of a CallAudioState (Android 9 to 13): its route mask and Bluetooth devices. */
    fun fromAudioState(
        supportedRouteMask: Int,
        route: Int,
        bluetooth: List<Pair<String, String?>>,
        activeBluetooth: String?,
    ): Pair<List<Endpoint>, String?> {
        val out = ArrayList<Endpoint>()
        if (supportedRouteMask and CallAudioState.ROUTE_EARPIECE != 0) {
            out.add(Endpoint(ROUTE_PREFIX + CallAudioState.ROUTE_EARPIECE, WireAudioRouteType.EARPIECE, "Earpiece"))
        }
        if (supportedRouteMask and CallAudioState.ROUTE_WIRED_HEADSET != 0) {
            out.add(Endpoint(ROUTE_PREFIX + CallAudioState.ROUTE_WIRED_HEADSET, WireAudioRouteType.WIRED, "Wired headset"))
        }
        if (supportedRouteMask and CallAudioState.ROUTE_SPEAKER != 0) {
            out.add(Endpoint(ROUTE_PREFIX + CallAudioState.ROUTE_SPEAKER, WireAudioRouteType.SPEAKER, "Speaker"))
        }
        if (supportedRouteMask and CallAudioState.ROUTE_BLUETOOTH != 0) {
            if (bluetooth.isEmpty()) {
                out.add(Endpoint(ROUTE_PREFIX + CallAudioState.ROUTE_BLUETOOTH, WireAudioRouteType.BLUETOOTH, "Bluetooth"))
            } else {
                for ((address, name) in bluetooth) {
                    out.add(Endpoint(BT_PREFIX + address, WireAudioRouteType.BLUETOOTH, name?.takeIf { it.isNotBlank() } ?: "Bluetooth"))
                }
            }
        }
        val current = when (route) {
            CallAudioState.ROUTE_BLUETOOTH ->
                activeBluetooth?.let { BT_PREFIX + it }?.takeIf { id -> out.any { it.id == id } }
                    ?: out.firstOrNull { it.type == WireAudioRouteType.BLUETOOTH }?.id
            CallAudioState.ROUTE_EARPIECE, CallAudioState.ROUTE_WIRED_HEADSET, CallAudioState.ROUTE_SPEAKER ->
                ROUTE_PREFIX + route
            else -> null
        }
        return out to current
    }

    /** The CallAudioState route constant to ask for a route id of [fromAudioState]. */
    fun legacyRouteFor(id: String): Int? {
        if (id.startsWith(BT_PREFIX)) return CallAudioState.ROUTE_BLUETOOTH
        if (!id.startsWith(ROUTE_PREFIX)) return null
        return id.removePrefix(ROUTE_PREFIX).toIntOrNull()?.takeIf {
            it == CallAudioState.ROUTE_EARPIECE || it == CallAudioState.ROUTE_WIRED_HEADSET ||
                it == CallAudioState.ROUTE_SPEAKER || it == CallAudioState.ROUTE_BLUETOOTH
        }
    }

    /** The route type of a CallEndpoint type (Android 14 and later). */
    fun typeOfEndpoint(endpointType: Int): WireAudioRouteType = when (endpointType) {
        CallEndpoint.TYPE_EARPIECE -> WireAudioRouteType.EARPIECE
        CallEndpoint.TYPE_SPEAKER -> WireAudioRouteType.SPEAKER
        CallEndpoint.TYPE_BLUETOOTH -> WireAudioRouteType.BLUETOOTH
        CallEndpoint.TYPE_WIRED_HEADSET -> WireAudioRouteType.WIRED
        else -> WireAudioRouteType.UNKNOWN
    }

    fun defaultEndpointName(type: WireAudioRouteType): String = when (type) {
        WireAudioRouteType.EARPIECE -> "Earpiece"
        WireAudioRouteType.SPEAKER -> "Speaker"
        WireAudioRouteType.BLUETOOTH -> "Bluetooth"
        WireAudioRouteType.WIRED -> "Wired headset"
        WireAudioRouteType.CAR -> "Car audio"
        WireAudioRouteType.UNKNOWN -> "Audio device"
    }
}
