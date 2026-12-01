package com.example.orders.ui.theme

import android.os.Build
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext

private val Brand = Color(0xFFFF5A1F)

private val LightBrand = lightColorScheme(primary = Brand, secondary = Color(0xFF5B6472))
private val DarkBrand = darkColorScheme(primary = Color(0xFFFF8A5B), secondary = Color(0xFFA3ACBA))

/**
 * Session 11, "Theming": one theme, colour roles everywhere, dynamic colour on Android 12+.
 * Components read MaterialTheme.colorScheme.primary, never a raw hex value.
 */
@Composable
fun AppTheme(
    dark: Boolean = isSystemInDarkTheme(),
    useDynamicColor: Boolean = false,
    content: @Composable () -> Unit,
) {
    val context = LocalContext.current
    val colors = when {
        useDynamicColor && Build.VERSION.SDK_INT >= 31 ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        dark -> DarkBrand
        else -> LightBrand
    }
    MaterialTheme(colorScheme = colors, content = content)
}
