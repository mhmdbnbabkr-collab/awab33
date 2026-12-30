package com.nexus.messenger.wifi

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.net.wifi.WifiManager
import android.os.Build
import androidx.core.content.ContextCompat

data class WifiSupportReport(
    val wifiEnabled: Boolean,
    val canUseLan: Boolean,
    val canUseWifiDirect: Boolean,
    val missingPermissions: List<String>
)

class WifiCapabilities(private val context: Context) {
    fun evaluate(): WifiSupportReport {
        val wifiManager = context.applicationContext
            .getSystemService(Context.WIFI_SERVICE) as? WifiManager

        val requiredPermissions = mutableListOf<String>().apply {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                add(Manifest.permission.NEARBY_WIFI_DEVICES)
            } else {
                add(Manifest.permission.ACCESS_FINE_LOCATION)
            }
        }

        val missing = requiredPermissions.filter { perm ->
            ContextCompat.checkSelfPermission(context, perm) != PackageManager.PERMISSION_GRANTED
        }

        val enabled = wifiManager?.isWifiEnabled == true
        return WifiSupportReport(
            wifiEnabled = enabled,
            canUseLan = enabled,
            canUseWifiDirect = enabled && missing.isEmpty(),
            missingPermissions = missing
        )
    }
}
