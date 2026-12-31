// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

package com.asptechinc.popseat

import android.app.Activity
import io.flutter.plugin.common.BinaryMessenger

/** F-Droid updates the application itself, so there is no updater in its builds. */
class Updater(
    @Suppress("UNUSED_PARAMETER") activity: Activity,
    @Suppress("UNUSED_PARAMETER") messenger: BinaryMessenger,
) {
    fun dispose() = Unit
}
