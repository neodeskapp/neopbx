package org.neopbx.neopbx_car

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * A stand-in for the car in debug builds only: the end-to-end test on an emulator connects a
 * "car", reads the model the car holds and taps its rows and buttons, the same way Android
 * Auto's session reports a car and a row's click listener sends its action id. The Desktop Head
 * Unit needs the Android Auto app from Google Play, signed in to a Google account, so CI cannot
 * run it (docs/mobile-car.md); the Car App Library's templates are tested with its own test
 * host in the unit tests. This file is in the debug source set: release builds have no class of
 * it, and the plugin finds it through [CarTestHostRegistrar] only where it exists.
 */
object CarTestHostRegistrar {
    /** Called by the plugin by name, so the plugin's own code does not need this class. */
    @JvmStatic
    fun attach(store: CarDataStore, messenger: BinaryMessenger): MethodChannel = CarTestHost(store).attach(messenger)
}

internal class CarTestHost(private val store: CarDataStore) {
    companion object {
        const val CHANNEL = "org.neopbx.car/test_host"
    }

    fun attach(messenger: BinaryMessenger): MethodChannel {
        val channel = MethodChannel(messenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "connect" -> {
                    val limit = (call.argument<Int>("maxListItems") ?: CarDataStore.DEFAULT_MAX_LIST_ITEMS)
                    store.updateDrivingState(
                        WireDrivingState(
                            connected = true,
                            platform = WireCarPlatform.ANDROID_AUTO,
                            driving = false,
                            phoneLocked = false,
                            maxListItems = CarFormatting.clampListLimit(limit).toLong(),
                        ),
                    )
                    result.success(null)
                }
                "disconnect" -> {
                    store.updateDrivingState(CarDataStore.defaultDrivingState())
                    result.success(null)
                }
                "model" -> result.success(modelJson(store.currentModel()).toString())
                "tap" -> {
                    val screenId = call.argument<String>("screenId") ?: ""
                    val itemId = call.argument<String>("itemId") ?: ""
                    result.success(tap(screenId, itemId))
                }
                else -> result.notImplemented()
            }
        }
        return channel
    }

    /**
     * What a tap on [itemId] of [screenId] does: sends the row's or button's action id and
     * answers "action", or answers "open:<screen>" for a row that opens a screen, or "none".
     */
    fun tap(screenId: String, itemId: String): String {
        val screen = store.screen(screenId) ?: return "none"
        val item = screen.sections.flatMap { it.items }.firstOrNull { it.id == itemId }
        val target = item?.screenId
        val action = item?.actionId ?: screen.buttons.firstOrNull { it.actionId == itemId }?.actionId
        return when {
            target != null -> "open:$target"
            action != null -> {
                store.dispatchAction(action, WireCarOrigin.ANDROID_AUTO)
                "action"
            }
            else -> "none"
        }
    }

    private fun modelJson(model: WireCarModel): JSONObject = JSONObject()
        .put("blocked", model.blocked)
        .put("root", model.rootScreenId)
        .put("language", model.languageCode)
        .put("tabs", JSONArray(model.tabs.map { JSONObject().put("title", it.title).put("screen", it.screenId) }))
        .put(
            "screens",
            JSONArray(
                model.screens.map { s ->
                    JSONObject()
                        .put("id", s.id)
                        .put("kind", s.kind.name.lowercase())
                        .put("title", s.title)
                        .put("message", s.message ?: "")
                        .put("empty", s.emptyText)
                        .put(
                            "items",
                            JSONArray(
                                s.sections.flatMap { it.items }.map { i ->
                                    JSONObject()
                                        .put("id", i.id)
                                        .put("title", i.title)
                                        .put("texts", JSONArray(i.texts))
                                        .put("action", i.actionId ?: "")
                                        .put("screen", i.screenId ?: "")
                                },
                            ),
                        )
                        .put("buttons", JSONArray(s.buttons.map { JSONObject().put("action", it.actionId).put("title", it.title) }))
                },
            ),
        )
}
