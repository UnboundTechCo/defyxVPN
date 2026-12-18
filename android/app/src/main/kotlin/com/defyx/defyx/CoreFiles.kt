package de.unboundtech.defyxvpn

import android.content.Context
import java.io.File

/**
 * The folder the core keeps its files in: the Warp identity, what it
 * learned per network, the configs it remembers and the saved flowline.
 *
 * It used to be in the cache folder, which Android may empty to free
 * space; losing it made the next Warp connect register again and time out.
 * It now lives with the app's files (left out of backups, as it is tied to
 * this device), and a folder kept from before is moved over once.
 */
object CoreFiles {
    private const val FOLDER = "defyx"

    fun directory(context: Context): File {
        val folder = File(context.noBackupFilesDir, FOLDER)
        if (!folder.exists()) {
            val old = File(context.cacheDir, FOLDER)
            if (!(old.isDirectory && old.renameTo(folder))) folder.mkdirs()
        }
        return folder
    }
}
