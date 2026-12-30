package com.nexus.messenger.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothManager
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.content.Context
import java.util.UUID

class BleTransportManager(private val context: Context) {
    companion object {
        val NEXUS_SERVICE_UUID: UUID = UUID.fromString("0000fef0-0000-1000-8000-00805f9b34fb")
        val NEXUS_TX_CHAR_UUID: UUID = UUID.fromString("0000fef1-0000-1000-8000-00805f9b34fb")
    }

    private val bluetoothManager =
        context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
    private var activeScanCallback: ScanCallback? = null

    @SuppressLint("MissingPermission")
    fun startScan(onDeviceFound: (name: String?, address: String, rssi: Int) -> Unit) {
        val scanner = bluetoothManager?.adapter?.bluetoothLeScanner ?: return
        stopScan()
        val callback = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                val device = result.device ?: return
                onDeviceFound(device.name, device.address, result.rssi)
            }
        }
        activeScanCallback = callback
        scanner.startScan(callback)
    }

    @SuppressLint("MissingPermission")
    fun stopScan() {
        val scanner = bluetoothManager?.adapter?.bluetoothLeScanner ?: return
        activeScanCallback?.let { scanner.stopScan(it) }
        activeScanCallback = null
    }
}
