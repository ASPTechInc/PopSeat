// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

package com.asptechinc.popseat

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Installs an update that lib/updater/ downloaded, with Android's own package
 * installer. Android refuses it unless it is signed with the same key.
 */
class Updater(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "com.asptechinc.popseat/updater")
    private val installer = activity.packageManager.packageInstaller
    private val action = "${activity.packageName}.INSTALL_STATUS"

    /** Android's question to the user, kept until the application is on the screen. */
    private var question: Intent? = null

    private val status =
        object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val result =
                    intent.getIntExtra(
                        PackageInstaller.EXTRA_STATUS,
                        PackageInstaller.STATUS_FAILURE,
                    )
                when (result) {
                    PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                        @Suppress("DEPRECATION")
                        question = intent.getParcelableExtra(Intent.EXTRA_INTENT)
                        if (activity.hasWindowFocus()) ask()
                    }
                    PackageInstaller.STATUS_SUCCESS -> Unit
                    else ->
                        channel.invokeMethod(
                            "failed",
                            intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE),
                        )
                }
            }
        }

    init {
        // Not exported or another application could send a false status with an intent
        // that ask() would open. ContextCompat also does this before Android 13.
        ContextCompat.registerReceiver(
            activity,
            status,
            IntentFilter(action),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "abis" -> result.success(Build.SUPPORTED_ABIS.toList())
                "prepare" -> prepare(File(call.arguments as String), result)
                "install" -> {
                    try {
                        install(call.arguments as Int)
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("install", error.message, null)
                    }
                }
                "ask" -> {
                    ask()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        activity.unregisterReceiver(status)
    }

    /** Hands the APK to Android without installing it. Returns the session ID. */
    private fun prepare(apk: File, result: MethodChannel.Result) {
        val main = Handler(Looper.getMainLooper())
        // Copying the APK takes a moment, so not on the main thread
        thread {
            try {
                // Clear what earlier, unfinished updates left behind
                installer.mySessions.forEach { installer.abandonSession(it.sessionId) }
                val params =
                    PackageInstaller.SessionParams(
                        PackageInstaller.SessionParams.MODE_FULL_INSTALL,
                    )
                params.setAppPackageName(activity.packageName)
                params.setSize(apk.length())
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    params.setRequireUserAction(
                        PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED,
                    )
                }
                val id = installer.createSession(params)
                installer.openSession(id).use { session ->
                    session.openWrite("update", 0, apk.length()).use { output ->
                        apk.inputStream().use { it.copyTo(output) }
                        session.fsync(output)
                    }
                }
                main.post { result.success(id) }
            } catch (error: Exception) {
                main.post { result.error("prepare", error.message, null) }
            }
        }
    }

    private fun install(id: Int) {
        val intent = Intent(action).setPackage(activity.packageName)
        // Android adds the result to the intent, so it must be mutable.
        val mutable =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        val pending =
            PendingIntent.getBroadcast(
                activity,
                id,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or mutable,
            )
        installer.openSession(id).use { it.commit(pending.intentSender) }
    }

    private fun ask() {
        question?.let {
            question = null
            activity.startActivity(it)
        }
    }
}
