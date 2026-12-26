package com.petrixon.fch

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Receives /continue links and passes them to the running app.
 *
 * A mail app may open a link inside its own task. With MainActivity as the
 * target that would start a second copy of the app without the open code screen.
 */
class OpenLinkActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(
            Intent(Intent.ACTION_VIEW, intent.data, this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
        finish()
    }
}
