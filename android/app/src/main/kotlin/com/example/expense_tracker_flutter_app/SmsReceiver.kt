package com.example.expense_tracker_flutter_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.telephony.SmsMessage

class SmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent?.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return

        val extras = intent.extras ?: return
        val pdus = extras.get("pdus") as? Array<*> ?: return
        val format = extras.getString("format")

        val messages = pdus.mapNotNull { pdu ->
            val bytes = pdu as? ByteArray ?: return@mapNotNull null
            SmsMessage.createFromPdu(bytes, format)
        }

        if (messages.isEmpty()) return

        val messageBody = messages.joinToString(separator = "") { it.messageBody ?: "" }
        val sender = messages.first().originatingAddress.orEmpty()

        val payload = mapOf(
            "messageBody" to messageBody,
            "senderPhoneNumber" to sender
        )

        MainActivity.smsChannel?.invokeMethod("onSmsReceived", payload)
    }
}
