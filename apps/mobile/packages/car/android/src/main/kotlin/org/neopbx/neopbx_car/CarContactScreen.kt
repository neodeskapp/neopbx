package org.neopbx.neopbx_car

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.CarIcon
import androidx.car.app.model.Header
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.core.graphics.drawable.IconCompat

/**
 * Contact detail screen pushed when a favourite has more than one number.
 *
 * Uses [PaneTemplate] for up to two numbers (matching Android Auto's two-action
 * limit on panes) and [ListTemplate] when three or four numbers are present.
 */
class CarContactScreen(
    carContext: CarContext,
    private val favourite: WireFavourite,
    private val strings: WireCarStrings,
    private val store: CarDataStore = CarDataStore.shared,
) : Screen(carContext) {

    override fun onGetTemplate(): Template {
        val numbers = CarFormatting.allNumbersForFavourite(favourite, strings)
        val header = Header.Builder()
            .setTitle(favourite.name)
            .setStartHeaderAction(Action.BACK)
            .build()

        return if (numbers.size <= CarFormatting.MAX_PANE_ACTIONS) {
            buildPaneTemplate(header, numbers)
        } else {
            buildNumbersListTemplate(header, numbers)
        }
    }

    private fun buildPaneTemplate(
        header: Header,
        numbers: List<WirePhoneNumber>,
    ): PaneTemplate {
        val callIcon = CarIcon.Builder(
            IconCompat.createWithResource(carContext, R.drawable.ic_neopbx_car_call),
        ).build()

        val paneBuilder = Pane.Builder()
        if (favourite.phoneSystemName.isNotBlank()) {
            val systemRow = Row.Builder()
                .setTitle(favourite.phoneSystemName)
                .apply {
                    favourite.subtitle?.takeIf { it.isNotBlank() }?.let { addText(it) }
                }
                .build()
            paneBuilder.addRow(systemRow)
        }

        for (entry in numbers) {
            val row = Row.Builder()
                .setTitle(entry.number)
                .addText(entry.label)
                .build()
            paneBuilder.addRow(row)

            val buttonTitle = if (numbers.size == 1) {
                strings.callAction
            } else {
                entry.label
            }
            val action = Action.Builder()
                .setTitle(buttonTitle)
                .setIcon(callIcon)
                .setOnClickListener { placeCall(entry.number) }
                .build()
            paneBuilder.addAction(action)
        }

        return PaneTemplate.Builder(paneBuilder.build())
            .setHeader(header)
            .build()
    }

    private fun buildNumbersListTemplate(
        header: Header,
        numbers: List<WirePhoneNumber>,
    ): ListTemplate {
        val callIcon = CarIcon.Builder(
            IconCompat.createWithResource(carContext, R.drawable.ic_neopbx_car_call),
        ).build()

        val listBuilder = ItemList.Builder()
        for (entry in numbers) {
            val subtitle = CarFormatting.joinAttributes(
                entry.label,
                favourite.phoneSystemName.takeIf { it.isNotBlank() },
            )
            val row = Row.Builder()
                .setTitle(entry.number)
                .addText(subtitle)
                .setImage(callIcon)
                .setOnClickListener { placeCall(entry.number) }
                .build()
            listBuilder.addItem(row)
        }

        return ListTemplate.Builder()
            .setHeader(header)
            .setSingleList(listBuilder.build())
            .build()
    }

    private fun placeCall(number: String) {
        store.enqueueOrDispatchCall(
            WireCallRequest(
                number = number,
                personName = favourite.name,
                contactId = favourite.id,
                phoneSystemId = favourite.phoneSystemId,
                origin = WireCarOrigin.ANDROID_AUTO,
            ),
        )
    }
}
