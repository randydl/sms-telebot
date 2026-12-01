// Copyright (c) 2025-2026 Pavel D. (teslor)
// SPDX-License-Identifier: AGPL-3.0-or-later

package com.teslor.sms_telebot

import android.app.Application
import android.content.pm.ApplicationInfo

class SmsTelebotApp : Application() {

    override fun onCreate() {
        super.onCreate()
        AppLog.configure(this, isDebugBuild())
    }

    private fun isDebugBuild(): Boolean {
        return (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
    }
}
