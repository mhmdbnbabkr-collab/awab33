package com.nexus.messenger.wifi

import java.io.BufferedInputStream
import java.io.BufferedOutputStream
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.util.concurrent.Executors

class LanSocketEngine(private val defaultPort: Int = 45880) {
    private val executor = Executors.newCachedThreadPool()
    private var serverSocket: ServerSocket? = null

    fun startServer(onPayload: (ByteArray, String) -> Unit) {
        if (serverSocket != null) return
        executor.execute {
            val server = ServerSocket(defaultPort)
            serverSocket = server
            while (!server.isClosed) {
                try {
                    val client = server.accept()
                    handleClient(client, onPayload)
                } catch (_: Exception) {
                    break
                }
            }
        }
    }

    private fun handleClient(socket: Socket, onPayload: (ByteArray, String) -> Unit) {
        executor.execute {
            socket.use { s ->
                val input = BufferedInputStream(s.getInputStream())
                val data = input.readBytes()
                if (data.isNotEmpty()) {
                    onPayload(data, s.inetAddress.hostAddress ?: "")
                }
            }
        }
    }

    fun sendPayload(host: String, port: Int = defaultPort, payload: ByteArray, timeoutMs: Int = 5000): Boolean {
        return try {
            Socket().use { socket ->
                socket.connect(InetSocketAddress(host, port), timeoutMs)
                BufferedOutputStream(socket.getOutputStream()).use { out ->
                    out.write(payload)
                    out.flush()
                }
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    fun stopServer() {
        serverSocket?.close()
        serverSocket = null
    }
}
