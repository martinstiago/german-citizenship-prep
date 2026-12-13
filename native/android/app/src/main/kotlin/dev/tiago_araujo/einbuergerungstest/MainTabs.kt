package dev.tiago_araujo.einbuergerungstest

import android.content.Context
import dev.hotwire.navigation.navigator.NavigatorConfiguration
import dev.hotwire.navigation.tabs.HotwireBottomTab

private fun tab(context: Context, title: Int, icon: Int, name: String, host: Int, path: String) = HotwireBottomTab(
    title = context.getString(title),
    iconResId = icon,
    configuration = NavigatorConfiguration(
        name = name,
        navigatorHostId = host,
        startLocation = BuildConfig.BASE_URL + path
    )
)

fun mainTabs(context: Context) =
    listOf(
        tab(context, R.string.tab_home, R.drawable.ic_tab_home, "home", R.id.home_navigator_host, "/"),
        tab(context, R.string.tab_catalogue, R.drawable.ic_tab_catalogue, "catalogue", R.id.catalogue_navigator_host, "/questions"),
        tab(context, R.string.tab_mock_test, R.drawable.ic_tab_mock_test, "mock-test", R.id.mock_test_navigator_host, "/mock_test/new")
    )
