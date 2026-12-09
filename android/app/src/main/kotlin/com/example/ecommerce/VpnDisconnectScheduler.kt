package com.x3vpn.x3app

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import com.wireguard.android.backend.GoBackend
import com.wireguard.android.backend.Tunnel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

private const val CHANNEL_NAME = "com.x3vpn.app/vpn_disconnect_scheduler"
private const val PREFS_NAME = "vpn_disconnect_scheduler"
private const val DEADLINE_KEY = "disconnect_at_epoch_ms"
private const val REQUEST_CODE = 42117
private const val TAG = "VpnDisconnect"

object VpnDisconnectScheduler {
    fun configure(activity: Activity, messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleDisconnect" -> {
                    val deadline = call.argument<Number>("disconnectAtEpochMs")?.toLong()
                    if (deadline == null) {
                        result.error("invalid_deadline", "Missing disconnect deadline", null)
                        return@setMethodCallHandler
                    }
                    saveDeadline(activity, deadline)
                    val exact = schedule(activity, deadline)
                    if (!exact) requestExactAlarmPermission(activity)
                    result.success(exact)
                }

                "cancelDisconnect" -> {
                    cancel(activity)
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    fun restorePendingSchedule(context: Context) {
        val deadline = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getLong(DEADLINE_KEY, 0L)
        if (deadline > 0L) schedule(context, deadline)
    }

    private fun saveDeadline(context: Context, deadline: Long) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putLong(DEADLINE_KEY, deadline)
            .apply()
    }

    private fun schedule(context: Context, deadline: Long): Boolean {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val operation = pendingIntent(context)
        alarmManager.cancel(operation)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            !alarmManager.canScheduleExactAlarms()
        ) {
            // Keep an inexact fallback until the user grants exact-alarm access.
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, deadline, operation)
            return false
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                deadline,
                operation,
            )
        } else {
            alarmManager.setExact(AlarmManager.RTC_WAKEUP, deadline, operation)
        }
        return true
    }

    private fun requestExactAlarmPermission(activity: Activity) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val intent = Intent(
            Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
            Uri.parse("package:${activity.packageName}"),
        )
        activity.startActivity(intent)
    }

    private fun cancel(context: Context) {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(pendingIntent(context))
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .remove(DEADLINE_KEY)
            .apply()
    }

    private fun pendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, VpnDisconnectReceiver::class.java)
        return PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}

class VpnDisconnectReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .remove(DEADLINE_KEY)
            .apply()

        val pendingResult = goAsync()
        Thread {
            try {
                val backend = GoBackend(context.applicationContext)
                for (tunnelName in backend.runningTunnelNames) {
                    backend.setState(ScheduledTunnel(tunnelName), Tunnel.State.DOWN, null)
                }
                Log.i(TAG, "VPN disconnected because its session expired")
            } catch (error: Throwable) {
                Log.e(TAG, "Unable to disconnect expired VPN session", error)
            } finally {
                pendingResult.finish()
            }
        }.start()
    }

    private class ScheduledTunnel(private val tunnelName: String) : Tunnel {
        override fun getName(): String = tunnelName

        override fun onStateChange(newState: Tunnel.State) = Unit
    }
}
