package br.com.simettrica

import android.app.Application
import io.branch.referral.Branch

class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()

        // Inicializa o Branch
        Branch.getAutoInstance(this)
    }
}
