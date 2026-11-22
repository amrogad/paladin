package com.amrogad.paladin

import android.app.Activity
import android.app.admin.DevicePolicyManager
import android.content.Intent
import android.os.Bundle

/** A QR setup only ever makes Paladin the owner of the whole phone (Strong tier), never a work profile. */
class ProvisioningMode : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(
            RESULT_OK,
            Intent().putExtra(DevicePolicyManager.EXTRA_PROVISIONING_MODE, DevicePolicyManager.PROVISIONING_MODE_FULLY_MANAGED_DEVICE),
        )
        finish()
    }
}

/** Runs once Paladin owns the phone, before the setup wizard ends: the rules go on now, and the app's own
 *  setup screens finish the rest on first open. */
class PolicyCompliance : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        try {
            Guard.setup(this)
        } catch (e: Exception) {
            android.util.Log.w(Guard.TAG, "setup after QR provisioning", e)
        }
        setResult(RESULT_OK)
        finish()
    }
}
