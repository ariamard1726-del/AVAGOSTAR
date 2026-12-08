package com.pnprojects.tarangfx.ui.settings

import android.content.Context
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.ViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewModelScope
import com.pnprojects.tarangfx.BuildConfig
import com.pnprojects.tarangfx.data.prefs.AppSettings
import com.pnprojects.tarangfx.data.prefs.SettingsRepository
import com.pnprojects.tarangfx.domain.model.Codec
import com.pnprojects.tarangfx.domain.model.ExportConfig
import com.pnprojects.tarangfx.ui.components.ChipRow
import com.pnprojects.tarangfx.ui.components.InfoDialog
import com.pnprojects.tarangfx.ui.components.ScreenTopBar
import com.pnprojects.tarangfx.ui.components.SelectPill
import com.pnprojects.tarangfx.ui.components.card
import com.pnprojects.tarangfx.ui.theme.AppColors
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalContext
import dagger.hilt.android.lifecycle.HiltViewModel
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import javax.inject.Inject

@HiltViewModel
class SettingsViewModel @Inject constructor(
    @ApplicationContext private val context: Context,
    private val repo: SettingsRepository,
) : ViewModel() {
    val settings = repo.settings.stateIn(viewModelScope, SharingStarted.Eagerly, AppSettings())
    val releasesPageUrl: String get() = "https://github.com/${BuildConfig.RELEASES_REPO}/releases/latest"
    fun setCodec(c: Codec) = viewModelScope.launch { repo.setDefaultCodec(c) }
    fun setBitrate(b: Int) = viewModelScope.launch { repo.setDefaultBitrate(b) }

    /** Clears waveform caches and stale export staging files (never touches published outputs). */
    fun clearCache(onDone: (Long) -> Unit) = viewModelScope.launch {
        val freed = withContext(Dispatchers.IO) {
            listOf(File(context.cacheDir, "peaks"), File(context.cacheDir, "exports")).sumOf { dir ->
                dir.walkBottomUp().filter { it.isFile }.sumOf { f -> f.length().also { f.delete() } }
            }
        }
        onDone(freed)
    }
}

@Composable
fun SettingsScreen(onBack: () -> Unit, vm: SettingsViewModel = hiltViewModel()) {
    val s by vm.settings.collectAsStateWithLifecycle()
    val context = LocalContext.current
    var cleared by remember { mutableStateOf<Long?>(null) }
    val currentLocales = androidx.appcompat.app.AppCompatDelegate.getApplicationLocales()
    val currentTag = if (currentLocales.isEmpty) "system" else (currentLocales[0]?.language ?: "system")
    val langOptions = listOf("system", "fa", "en")
    val langLabels = mapOf(
        "system" to androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.language_system),
        "fa" to androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.language_fa),
        "en" to androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.language_en),
    )
    Column(Modifier.fillMaxSize().background(AppColors.Canvas)) {
        ScreenTopBar(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.settings), onBack)
        Column(Modifier.verticalScroll(rememberScrollState()).padding(16.dp)) {
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.language), style = MaterialTheme.typography.titleSmall)
                Spacer(Modifier.height(8.dp))
                ChipRow(langOptions, { langLabels[it] ?: it }, currentTag) { tag ->
                    val localeList = androidx.core.os.LocaleListCompat.forLanguageTags(
                        if (tag == "system") "" else tag,
                    )
                    androidx.appcompat.app.AppCompatDelegate.setApplicationLocales(localeList)
                }
            }
            Spacer(Modifier.height(16.dp))
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.default_export_format), style = MaterialTheme.typography.titleSmall)
                Spacer(Modifier.height(8.dp))
                ChipRow(Codec.entries, { it.label }, s.defaultCodec) { vm.setCodec(it) }
                Spacer(Modifier.height(12.dp))
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.default_bitrate), style = MaterialTheme.typography.titleSmall)
                Spacer(Modifier.height(8.dp))
                ChipRow(ExportConfig.BITRATES, { "$it kbps" }, s.defaultBitrate) { vm.setBitrate(it) }
            }
            Spacer(Modifier.height(16.dp))
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.storage), style = MaterialTheme.typography.titleSmall)
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.storage_desc), style = MaterialTheme.typography.bodySmall)
                Spacer(Modifier.height(8.dp))
                SelectPill(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.clear_cache), false) { vm.clearCache { cleared = it } }
            }
            Spacer(Modifier.height(16.dp))
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.privacy), style = MaterialTheme.typography.titleSmall)
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.privacy_desc), style = MaterialTheme.typography.bodySmall)
            }
            Spacer(Modifier.height(16.dp))
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.about), style = MaterialTheme.typography.titleSmall)
                Text(
                    "Version ${BuildConfig.VERSION_NAME}\n" +
                        "TarangFX is free software under the GNU AGPL v3.0 or later. Source code: " +
                        "github.com/PN-Projects/TarangFX_android\n\n" +
                        "Open-source components: FFmpeg (LGPL 2.1+), LAME (LGPL), libopus/libvorbis/libogg (BSD), " +
                        "Rubber Band Library (GPL 2+), TagLib (LGPL 2.1 / MPL 1.1), Google Oboe (Apache 2.0), " +
                        "ONNX Runtime (MIT), GTCRN (MIT), DeepFilterNet3 (MIT / Apache 2.0), nlohmann/json (MIT), " +
                        "Plus Jakarta Sans (OFL 1.1).\n\nMade with ♥ at PN-projects by TeamPrabodhNandini",
                    style = MaterialTheme.typography.bodySmall,
                )
            }
            Spacer(Modifier.height(16.dp))
            Column(Modifier.card()) {
                Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.updates), style = MaterialTheme.typography.titleSmall)
                Spacer(Modifier.height(8.dp))
                Row(
                    Modifier.fillMaxWidth().clickable(role = androidx.compose.ui.semantics.Role.Button) {
                        try {
                            context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(vm.releasesPageUrl)))
                        } catch (_: ActivityNotFoundException) {
                            Toast.makeText(context, com.pnprojects.tarangfx.R.string.no_app_can_open, Toast.LENGTH_LONG).show()
                        }
                    }.padding(vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Column(Modifier.weight(1f)) {
                        Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.check_for_updates), style = MaterialTheme.typography.bodyLarge)
                        Text(androidx.compose.ui.res.stringResource(com.pnprojects.tarangfx.R.string.manual_updates_desc), style = MaterialTheme.typography.bodySmall, color = AppColors.TextSecondary)
                    }
                }
            }
        }
    }
    cleared?.let { InfoDialog("Cache cleared", "Freed ${it / 1024} KB.") { cleared = null } }
}
