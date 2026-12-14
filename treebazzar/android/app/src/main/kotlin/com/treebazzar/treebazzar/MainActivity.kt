package com.treebazzar.treebazzar

import android.content.IntentSender
import android.content.pm.ApplicationInfo
import android.os.Bundle
import android.util.Log
import android.view.WindowManager
import androidx.lifecycle.Lifecycle
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private val updateManager by lazy { AppUpdateManagerFactory.create(this) }
    private var updateStarted = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        updateStarted = savedInstanceState?.getBoolean("playUpdateStarted") ?: false
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putBoolean("playUpdateStarted", updateStarted)
    }

    override fun onResume() {
        super.onResume()
        if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0) return

        updateManager.appUpdateInfo
            .addOnSuccessListener(this) { info ->
                if (!lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED) || isFinishing) {
                    return@addOnSuccessListener
                }
                val shouldStart = when (info.updateAvailability()) {
                    UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS -> true
                    UpdateAvailability.UPDATE_AVAILABLE ->
                        !updateStarted && info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)
                    else -> false
                }
                if (!shouldStart) return@addOnSuccessListener

                try {
                    if (updateManager.startUpdateFlowForResult(
                            info,
                            this,
                            AppUpdateOptions.defaultOptions(AppUpdateType.IMMEDIATE),
                            PLAY_UPDATE_REQUEST_CODE
                        )
                    ) {
                        updateStarted = true
                    }
                } catch (error: IntentSender.SendIntentException) {
                    Log.w("PlayUpdate", "Could not open the Play update prompt", error)
                }
            }
            .addOnFailureListener(this) { error ->
                Log.w("PlayUpdate", "Could not check for a Play update", error)
            }
    }

    private companion object {
        const val PLAY_UPDATE_REQUEST_CODE = 2101
    }
}
