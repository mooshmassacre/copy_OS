# macOS user guide — COPY_OS 1.8

## Download and start

1. Download the program: [copy_OS.zip](https://github.com/mooshmassacre/copy_OS/releases/latest/download/copy_OS.zip).
2. Download the **Mac** launcher: [start_copy_OS_MAC.zip](https://github.com/mooshmassacre/copy_OS/releases/latest/download/start_copy_OS_MAC.zip).
3. Double-click each ZIP to extract it. Safari may already have done this for you.
4. Move **start_copy_OS_MAC.command** into the extracted `copy_OS` folder, next to `copy_OS.py` and `config.json`.
5. Double-click **start_copy_OS_MAC.command**. COPY_OS opens in Terminal.
6. Enter the source and destination folder paths and select your copy mode. Try Dry Run first.

### If macOS blocks the launcher

macOS may say it cannot verify the file because it came from the internet. If you downloaded it from the link above and want to continue:

1. Close the message without moving the file to the Trash.
2. Open **System Settings > Privacy & Security** and scroll down to **Security**.
3. Next to the message about `start_copy_OS_MAC.command`, click **Open Anyway** and confirm.

### Python is installed for you

Each time it opens, the launcher asks python.org for the latest Python version. If you do not have it, the launcher downloads the official installer, checks that it is signed by the Python Software Foundation, installs it and then opens COPY_OS.

- macOS asks for an administrator password before installing.
- If you are offline, cancel the password or the installation fails, the launcher uses any Python 3.9 or newer already on the Mac.

Mount your NAS share in Finder before starting. Mounted shares are usually under `/Volumes`. Logs and reports are written into the `logs` directory beside the script.

You can drag folders from Finder into the source/destination prompts: escaped spaces and quoted paths are accepted. Plain paths containing spaces also work.

## Controls

Press **Spacebar** to pause/resume or **Esc** to cancel. See the [keyboard controls section](../README.md#keyboard-controls). Press Enter at the final prompt to finish.

## Troubleshooting

- **Python could not be installed automatically:** check your internet connection and open the launcher again. If it still fails, install Python from [python.org](https://www.python.org/downloads/macos/), then open the launcher again.
- **Could not find copy_OS.py:** move `start_copy_OS_MAC.command` into the extracted `copy_OS` folder, next to `copy_OS.py`.
- **Opens in an editor:** choose **Open With > Terminal**.
- **Permission denied or no access privileges:** download `start_copy_OS_MAC.zip` again and extract it by double-clicking it in Finder. Downloading the `.command` file on its own removes its permission to open.
- **macOS blocks the downloaded file:** see [If macOS blocks the launcher](#if-macos-blocks-the-launcher).
- **Folder access denied:** check the selected paths and any macOS folder/network-volume access prompts.
- **Nonzero exit code:** read the error displayed above the message; the launcher waits for Enter.

The launcher was tested locally with Dry Run, paths containing spaces, missing-script handling and error exit codes. The user confirmed successful double-click execution on macOS. Automatic Python installation has not been tested on a real Mac yet.

Copyright (c) 2026 @moosmassacre <mooshmassacre@mail.com>. MIT License.

