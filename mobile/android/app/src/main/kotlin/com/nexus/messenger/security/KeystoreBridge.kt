package com.nexus.messenger.security

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.Signature
import java.security.spec.ECGenParameterSpec

class KeystoreBridge(
    private val keyAlias: String = "nexus_device_identity_key_v1"
) {
    private val androidKeyStore = "AndroidKeyStore"

    private fun getKeyStore(): KeyStore =
        KeyStore.getInstance(androidKeyStore).apply { load(null) }

    fun hasIdentityKey(): Boolean = getKeyStore().containsAlias(keyAlias)

    fun getOrCreateIdentityPublicKeyBase64(): String {
        val ks = getKeyStore()
        if (!ks.containsAlias(keyAlias)) {
            generateIdentityKeyPair()
        }
        val entry = ks.getEntry(keyAlias, null) as KeyStore.PrivateKeyEntry
        return Base64.encodeToString(entry.certificate.publicKey.encoded, Base64.NO_WRAP)
    }

    private fun generateIdentityKeyPair() {
        val purposes = KeyProperties.PURPOSE_SIGN or KeyProperties.PURPOSE_VERIFY
        val specBuilder = KeyGenParameterSpec.Builder(keyAlias, purposes)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                specBuilder.setIsStrongBoxBacked(true)
            } catch (_: Throwable) {
                specBuilder.setIsStrongBoxBacked(false)
            }
        }

        val generator = KeyPairGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_EC,
            androidKeyStore
        )
        generator.initialize(specBuilder.build())
        generator.generateKeyPair()
    }

    fun signPayloadBase64(payloadBytes: ByteArray): String {
        val ks = getKeyStore()
        val entry = ks.getEntry(keyAlias, null) as KeyStore.PrivateKeyEntry
        val signature = Signature.getInstance("SHA256withECDSA").apply {
            initSign(entry.privateKey)
            update(payloadBytes)
        }
        return Base64.encodeToString(signature.sign(), Base64.NO_WRAP)
    }

    fun rotateIdentityKey(newAlias: String = keyAlias): String {
        val ks = getKeyStore()
        if (ks.containsAlias(newAlias)) {
            ks.deleteEntry(newAlias)
        }
        return KeystoreBridge(newAlias).getOrCreateIdentityPublicKeyBase64()
    }
}
