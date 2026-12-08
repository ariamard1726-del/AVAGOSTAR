package com.pnprojects.tarangfx.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.pnprojects.tarangfx.R

/** Plus Jakarta Sans (SIL OFL 1.1), bundled locally — no downloadable fonts (offline mandate). */
val JakartaSans = FontFamily(
    Font(R.font.plus_jakarta_sans_regular, FontWeight.Normal),
    Font(R.font.plus_jakarta_sans_medium, FontWeight.Medium),
    Font(R.font.plus_jakarta_sans_semibold, FontWeight.SemiBold),
    Font(R.font.plus_jakarta_sans_bold, FontWeight.Bold),
    Font(R.font.plus_jakarta_sans_extrabold, FontWeight.ExtraBold),
)

/** Vazirmatn (SIL OFL 1.1), bundled locally for Persian UI. */
val Vazirmatn = FontFamily(
    Font(R.font.vazirmatn_regular, FontWeight.Normal),
    Font(R.font.vazirmatn_medium, FontWeight.Medium),
    Font(R.font.vazirmatn_medium, FontWeight.SemiBold),
    Font(R.font.vazirmatn_bold, FontWeight.Bold),
    Font(R.font.vazirmatn_bold, FontWeight.ExtraBold),
)

/** Tabular monospace numerals so timestamps never jitter during playback and always stay Latin. */
val TabularNums = TextStyle(fontFamily = FontFamily.Monospace, fontFeatureSettings = "tnum")

private val base = TextStyle(fontFamily = JakartaSans, color = AppColors.TextPrimary)
private val baseFa = TextStyle(fontFamily = Vazirmatn, color = AppColors.TextPrimary)

private fun buildTypography(baseStyle: TextStyle) = Typography(
    displaySmall = baseStyle.copy(fontSize = 32.sp, fontWeight = FontWeight.Bold),
    headlineMedium = baseStyle.copy(fontSize = 26.sp, fontWeight = FontWeight.Bold),
    headlineSmall = baseStyle.copy(fontSize = 22.sp, fontWeight = FontWeight.Bold),
    titleLarge = baseStyle.copy(fontSize = 20.sp, fontWeight = FontWeight.Bold),
    titleMedium = baseStyle.copy(fontSize = 16.sp, fontWeight = FontWeight.SemiBold),
    titleSmall = baseStyle.copy(fontSize = 14.sp, fontWeight = FontWeight.SemiBold),
    bodyLarge = baseStyle.copy(fontSize = 16.sp, fontWeight = FontWeight.Normal),
    bodyMedium = baseStyle.copy(fontSize = 14.sp, fontWeight = FontWeight.Normal),
    bodySmall = baseStyle.copy(fontSize = 12.sp, fontWeight = FontWeight.Normal, color = AppColors.TextSecondary),
    labelLarge = baseStyle.copy(fontSize = 15.sp, fontWeight = FontWeight.Bold),
    labelMedium = baseStyle.copy(fontSize = 13.sp, fontWeight = FontWeight.Medium),
    labelSmall = baseStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.Medium),
)

val AppTypography = buildTypography(base)
val PersianTypography = buildTypography(baseFa)
