package com.lexiconrealms.lexicon_realms.billing

import android.content.Context
import android.content.pm.PackageManager
import android.util.Base64
import androidx.activity.ComponentActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import ir.cafebazaar.poolakey.Connection
import ir.cafebazaar.poolakey.Payment
import ir.cafebazaar.poolakey.config.PaymentConfiguration
import ir.cafebazaar.poolakey.config.SecurityCheck
import ir.cafebazaar.poolakey.entity.PurchaseInfo
import ir.cafebazaar.poolakey.entity.SkuDetails
import ir.cafebazaar.poolakey.exception.AbortedException
import ir.cafebazaar.poolakey.exception.BazaarNotFoundException
import ir.cafebazaar.poolakey.exception.BazaarNotSupportedException
import ir.cafebazaar.poolakey.exception.ConsumeFailedException
import ir.cafebazaar.poolakey.exception.DisconnectException
import ir.cafebazaar.poolakey.exception.IAPNotSupportedException
import ir.cafebazaar.poolakey.exception.PurchaseHijackedException
import ir.cafebazaar.poolakey.exception.ResultNotOkayException
import ir.cafebazaar.poolakey.exception.SubsNotSupportedException
import ir.cafebazaar.poolakey.request.PurchaseRequest
import java.security.KeyFactory
import java.security.Signature
import java.security.spec.X509EncodedKeySpec

class CafeBazaarBillingPlugin : FlutterPlugin, ActivityAware, MethodCallHandler {

    private var channel: MethodChannel? = null
    private var context: Context? = null
    private var payment: Payment? = null
    private var connection: Connection? = null
    private var isConnected: Boolean = false
    private var activityBinding: ActivityPluginBinding? = null
    private val pendingConnectResults = mutableListOf<MethodChannel.Result>()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        completeConnectError(ERR_DISCONNECTED, "Billing engine detached")
        disconnectPayment()
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivity() {
        activityBinding = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isAvailable" -> result.success(isBazaarInstalled())
            "connect" -> connect(call, result)
            "disconnect" -> {
                completeConnectError(ERR_DISCONNECTED, "Billing was disconnected")
                disconnectPayment()
                result.success(true)
            }
            "getSkuDetails" -> getSkuDetails(call, result)
            "getPurchases" -> getPurchases(result)
            "purchase" -> purchase(call, result)
            "consume" -> consume(call, result)
            "verifySignature" -> verifySignature(call, result)
            else -> result.notImplemented()
        }
    }

    private fun isBazaarInstalled(): Boolean {
        val ctx = context ?: return false
        return try {
            @Suppress("DEPRECATION")
            ctx.packageManager.getPackageInfo(BAZAAR_PACKAGE, 0) != null
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun connect(call: MethodCall, result: MethodChannel.Result) {
        val ctx = context
        if (ctx == null) {
            result.error(ERR_UNAVAILABLE, "Billing context is not attached", null)
            return
        }
        if (isConnected) {
            result.success(true)
            return
        }
        val rsaPublicKey = call.argument<String>("rsaPublicKey")
        if (rsaPublicKey.isNullOrBlank()) {
            result.error(ERR_DEVELOPER_ERROR, "Missing RSA public key", null)
            return
        }
        pendingConnectResults.add(result)
        if (connection != null) return
        val config = PaymentConfiguration(
            localSecurityCheck = SecurityCheck.Enable(rsaPublicKey.trim()),
        )
        payment = Payment(context = ctx, config = config)
        connection = payment?.connect {
            connectionSucceed {
                isConnected = true
                completeConnectSuccess()
            }
            connectionFailed { throwable ->
                resetPayment()
                completeConnectError(
                    errorCodeFor(throwable),
                    throwable.message ?: "Could not connect to Bazaar billing",
                )
            }
            disconnected {
                resetPayment()
                completeConnectError(ERR_DISCONNECTED, "Bazaar billing disconnected")
            }
        }
    }

    private fun completeConnectSuccess() {
        val results = pendingConnectResults.toList()
        pendingConnectResults.clear()
        results.forEach { it.success(true) }
    }

    private fun completeConnectError(code: String, message: String) {
        val results = pendingConnectResults.toList()
        pendingConnectResults.clear()
        results.forEach { it.error(code, message, null) }
    }

    private fun resetPayment() {
        isConnected = false
        connection = null
        payment = null
    }

    private fun disconnectPayment() {
        val activeConnection = connection
        resetPayment()
        activeConnection?.disconnect()
    }

    private fun connectedPayment(): Payment? = if (isConnected) payment else null

    private fun getSkuDetails(call: MethodCall, result: MethodChannel.Result) {
        val activePayment = connectedPayment()
        if (activePayment == null) {
            result.error(ERR_DISCONNECTED, "Billing is not connected", null)
            return
        }
        val skuIds = call.argument<List<String>>("skuIds").orEmpty()
        if (skuIds.isEmpty()) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }
        activePayment.getInAppSkuDetails(skuIds) {
            getSkuDetailsSucceed { details -> result.success(details.map { it.toBillingMap() }) }
            getSkuDetailsFailed { throwable -> result.fail(throwable) }
        }
    }

    private fun getPurchases(result: MethodChannel.Result) {
        val activePayment = connectedPayment()
        if (activePayment == null) {
            result.error(ERR_DISCONNECTED, "Billing is not connected", null)
            return
        }
        activePayment.getPurchasedProducts {
            querySucceed { purchases -> result.success(purchases.map { it.toBillingMap() }) }
            queryFailed { throwable -> result.fail(throwable) }
        }
    }

    private fun purchase(call: MethodCall, result: MethodChannel.Result) {
        val activePayment = connectedPayment()
        val registry = (activityBinding?.activity as? ComponentActivity)?.activityResultRegistry
        if (activePayment == null || registry == null) {
            result.error(ERR_DISCONNECTED, "Billing is not connected to an activity", null)
            return
        }
        val productId = call.argument<String>("productId")
        if (productId.isNullOrBlank()) {
            result.error(ERR_DEVELOPER_ERROR, "Missing productId", null)
            return
        }
        val request = PurchaseRequest(
            productId = productId,
            payload = call.argument<String>("payload"),
            dynamicPriceToken = call.argument<String>("dynamicPriceToken"),
        )
        activePayment.purchaseProduct(registry = registry, request = request) {
            purchaseFlowBegan { }
            failedToBeginFlow { throwable -> result.fail(throwable) }
            purchaseSucceed { purchase -> result.success(purchase.toBillingMap()) }
            purchaseCanceled { result.error(ERR_CANCELED, "Purchase canceled by user", null) }
            purchaseFailed { throwable -> result.fail(throwable) }
        }
    }

    private fun consume(call: MethodCall, result: MethodChannel.Result) {
        val activePayment = connectedPayment()
        if (activePayment == null) {
            result.error(ERR_DISCONNECTED, "Billing is not connected", null)
            return
        }
        val token = call.argument<String>("purchaseToken")
        if (token.isNullOrBlank()) {
            result.error(ERR_DEVELOPER_ERROR, "Missing purchaseToken", null)
            return
        }
        activePayment.consumeProduct(token) {
            consumeSucceed { result.success(true) }
            consumeFailed { throwable -> result.fail(throwable) }
        }
    }

    private fun verifySignature(call: MethodCall, result: MethodChannel.Result) {
        val publicKey = call.argument<String>("rsaPublicKey")
        val signedData = call.argument<String>("signedData")
        val signature = call.argument<String>("signature")
        if (publicKey.isNullOrBlank() || signedData == null || signature.isNullOrBlank()) {
            result.error(ERR_DEVELOPER_ERROR, "Missing verification arguments", null)
            return
        }
        result.success(verifyRsaSignature(publicKey.trim(), signedData, signature))
    }

    private fun verifyRsaSignature(
        encodedPublicKey: String,
        signedData: String,
        signature: String,
    ): Boolean {
        return try {
            val keyBytes = Base64.decode(encodedPublicKey, Base64.DEFAULT)
            val publicKey = KeyFactory.getInstance("RSA")
                .generatePublic(X509EncodedKeySpec(keyBytes))
            val verifier = Signature.getInstance("SHA1withRSA")
            verifier.initVerify(publicKey)
            verifier.update(signedData.toByteArray(Charsets.UTF_8))
            verifier.verify(Base64.decode(signature, Base64.DEFAULT))
        } catch (_: Exception) {
            false
        }
    }

    private fun MethodChannel.Result.fail(throwable: Throwable) {
        error(errorCodeFor(throwable), throwable.message ?: throwable.javaClass.simpleName, null)
    }

    private fun errorCodeFor(throwable: Throwable): String = when (throwable) {
        is AbortedException -> ERR_CANCELED
        is BazaarNotFoundException, is BazaarNotSupportedException,
        is IAPNotSupportedException, is SubsNotSupportedException -> ERR_UNAVAILABLE
        is PurchaseHijackedException -> ERR_HIJACKED
        is DisconnectException -> ERR_DISCONNECTED
        is ConsumeFailedException -> ERR_CONSUME_FAILED
        is ResultNotOkayException -> ERR_ERROR
        else -> ERR_ERROR
    }

    private fun PurchaseInfo.toBillingMap(): Map<String, Any?> = mapOf(
        "orderId" to orderId,
        "purchaseToken" to purchaseToken,
        "payload" to payload,
        "packageName" to packageName,
        "purchaseState" to purchaseState.name,
        "purchaseTime" to purchaseTime,
        "productId" to productId,
        "originalJson" to originalJson,
        "dataSignature" to dataSignature,
    )

    private fun SkuDetails.toBillingMap(): Map<String, Any?> = mapOf(
        "sku" to sku,
        "type" to type,
        "price" to price,
        "title" to title,
        "description" to description,
    )

    companion object {
        const val CHANNEL_NAME = "lexicon_realms/billing"
        private const val BAZAAR_PACKAGE = "com.farsitel.bazaar"

        const val ERR_CANCELED = "USER_CANCELED"
        const val ERR_UNAVAILABLE = "BILLING_UNAVAILABLE"
        const val ERR_DEVELOPER_ERROR = "DEVELOPER_ERROR"
        const val ERR_DISCONNECTED = "DISCONNECTED"
        const val ERR_CONSUME_FAILED = "CONSUME_FAILED"
        const val ERR_HIJACKED = "PURCHASE_HIJACKED"
        const val ERR_ERROR = "BILLING_ERROR"
    }
}
