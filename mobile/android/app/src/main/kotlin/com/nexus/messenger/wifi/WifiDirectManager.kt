package com.nexus.messenger.wifi

import android.annotation.SuppressLint
import android.content.Context
import android.net.wifi.p2p.WifiP2pConfig
import android.net.wifi.p2p.WifiP2pDeviceList
import android.net.wifi.p2p.WifiP2pManager

class WifiDirectManager(private val context: Context) {
    private val manager: WifiP2pManager? =
        context.getSystemService(Context.WIFI_P2P_SERVICE) as? WifiP2pManager
    private val channel: WifiP2pManager.Channel? =
        manager?.initialize(context, context.mainLooper, null)

    @SuppressLint("MissingPermission")
    fun discoverPeers(onSuccess: () -> Unit, onFailure: (Int) -> Unit) {
        val m = manager ?: return onFailure(-1)
        val c = channel ?: return onFailure(-2)
        m.discoverPeers(c, object : WifiP2pManager.ActionListener {
            override fun onSuccess() = onSuccess()
            override fun onFailure(reason: Int) = onFailure(reason)
        })
    }

    @SuppressLint("MissingPermission")
    fun requestPeers(onPeers: (WifiP2pDeviceList) -> Unit) {
        val m = manager ?: return
        val c = channel ?: return
        m.requestPeers(c) { peers -> onPeers(peers) }
    }

    @SuppressLint("MissingPermission")
    fun connectToDevice(deviceAddress: String, onSuccess: () -> Unit, onFailure: (Int) -> Unit) {
        val m = manager ?: return onFailure(-1)
        val c = channel ?: return onFailure(-2)
        val config = WifiP2pConfig().apply {
            this.deviceAddress = deviceAddress
        }
        m.connect(c, config, object : WifiP2pManager.ActionListener {
            override fun onSuccess() = onSuccess()
            override fun onFailure(reason: Int) = onFailure(reason)
        })
    }
}
