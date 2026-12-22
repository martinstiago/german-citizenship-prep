package dev.tiago_araujo.einbuergerungstest

import android.app.Application
import dev.hotwire.core.config.Hotwire
import dev.hotwire.core.logging.HotwireLogLevel
import dev.hotwire.core.turbo.config.PathConfiguration
import dev.hotwire.navigation.config.defaultFragmentDestination
import dev.hotwire.navigation.config.registerFragmentDestinations
import dev.hotwire.navigation.fragments.HotwireWebFragment

class EinbuergerungstestApplication : Application() {
    override fun onCreate() {
        super.onCreate()

        // Every page is the web app's own HTML, shown in a WebView with native navigation.
        Hotwire.defaultFragmentDestination = HotwireWebFragment::class
        Hotwire.registerFragmentDestinations(HotwireWebFragment::class)

        Hotwire.config.webViewDebuggingEnabled = BuildConfig.DEBUG
        // The Rails app recognizes the shell by this prefix (plus the "Hotwire Native Android" part Hotwire adds).
        Hotwire.config.applicationUserAgentPrefix = "Einbuergerungstest;"
        Hotwire.config.logger.logLevel = if (BuildConfig.DEBUG) HotwireLogLevel.DEBUG else HotwireLogLevel.NONE

        // Bundled copy of public/configurations/android_v1.json (works offline) refreshed from the server.
        Hotwire.loadPathConfiguration(
            context = this,
            location = PathConfiguration.Location(
                assetFilePath = "json/path-configuration.json",
                remoteFileUrl = "${BuildConfig.BASE_URL}/configurations/android_v1.json"
            )
        )
    }
}
