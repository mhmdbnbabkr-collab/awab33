package com.nexus.messenger.bluetooth

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.ContextCompat

data class BleSupportReport(
    val supported: Boolean,
    val enabled: Boolean,
    val canAdvertise: Boolean,
    val canScan: Boolean,
    val missingPermissions: List<String>,
    val reason: String? = null
)

class BleCapabilities(private val context: Context) {
    fun evaluate(): BleSupportReport {
        val manager = context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
        val adapter: BluetoothAdapter? = manager?.adapter

        if (adapter == null) {
            return BleSupportReport(
                supported = false,
                enabled = false,
                canAdvertise = false,
                canScan = false,
                missingPermissions = emptyList(),
                reason = "BLUETOOTH_UNSUPPORTED"
            )
        }

        val requiredPermissions = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            listOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_ADVERTISE,
                Manifest.permission.BLUETOOTH_CONNECT
            )
        } else {
            listOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

        val missing = requiredPermissions.filter { perm ->
            ContextCompat.checkSelfPermission(context, perm) != PackageManager.PERMISSION_GRANTED
        }

        val advertiserAvailable = adapter.bluetoothLeAdvertiser != null
        val scannerAvailable = adapter.bluetoothLeScanner != null

        return BleSupportReport(
            supported = advertiserAvailable || scannerAvailable,
            enabled = adapter.isEnabled,
            canAdvertise = advertiserAvailable && missing.isEmpty(),
            canScan = scannerAvailable && missing.isEmpty(),
            missingPermissions = missing,
            reason = if (missing.isNotEmpty()) "MISSING_PERMISSIONS" else null
        )
    }
}
