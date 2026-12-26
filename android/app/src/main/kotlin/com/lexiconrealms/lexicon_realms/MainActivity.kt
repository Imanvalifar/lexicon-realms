package com.lexiconrealms.lexicon_realms

import com.lexiconrealms.lexicon_realms.billing.CafeBazaarBillingPlugin
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(CafeBazaarBillingPlugin())
    }
}
