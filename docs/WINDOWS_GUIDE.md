# Windows user guide — COPY_OS 1.8

## Download and install

1. Download the program: [copy_OS.zip](https://github.com/mooshmassacre/copy_OS/releases/latest/download/copy_OS.zip).
2. Download the **Windows** launcher: [start_copy_OS_WINDOWS.bat](https://github.com/mooshmassacre/copy_OS/releases/latest/download/start_copy_OS_WINDOWS.bat).
3. Right-click **copy_OS.zip** and select **Extract All**.
4. Move **start_copy_OS_WINDOWS.bat** into the extracted folder, next to `copy_OS.py` and `config.json`. Do not put it inside the ZIP.
5. Double-click **start_copy_OS_WINDOWS.bat**.

Windows may show a security warning the first time because the file came from the internet. If you downloaded it from the link above and want to continue, choose **Run**, or **More info > Run anyway**. If your browser holds the download, choose to keep the file.

### Python is installed for you

Each time it opens, the launcher asks python.org for the latest Python version. If you do not have it, the launcher downloads the official installer, checks that it is signed by the Python Software Foundation, installs it and then opens COPY_OS.

- Python is installed for your Windows account only, without administrator privileges.
- Python versions you already have are not removed, except that an older update of the same version may be replaced. PATH is not changed.
- If you are offline or the installation fails, the launcher uses any Python 3.9 or newer already on the computer.

## Start a backup

1. Enter the source folder, for example `D:\Projects`.
2. Enter the destination folder, for example `\\NAS\Backups\Projects` or `E:\Backups`.
3. Choose **2 — Dry Run** for an initial simulation. It creates logs and a report, but no destination files.
4. For a real copy, choose **1 — Normal backup**.
5. Choose **1 — Fast copy** or **2 — Secure copy**.

Both modes skip files considered up to date using size and modification time. Secure mode verifies transferred files using SHA-256 before replacement; it does not hash skipped files. Files that exist only at the destination are not deleted.

Open the NAS share in File Explorer first and confirm that you can access it using your normal Windows account. Run one COPY_OS instance per destination at a time.

## Pause, resume and cancel

Keep the terminal focused:

- **Spacebar:** pause or resume.
- **Esc:** cancel.
These controls do not require Enter. During copying or hashing, a blocked operating-system read/write must return before input can be handled. Cancellation preserves completed copies and attempts to remove the active temporary file. Use the cancellation controls rather than closing the terminal window.

At completion, review the summary and press Enter to exit.

## Configuration and reports

Edit `config.json` beside the script to adjust retry limits and additional exclusions. Restart COPY_OS after editing it. See the [configuration reference](../README.md#configuration) for valid options.

When started with the BAT file, logs and reports are written into the project's `logs` folder. Keep the extracted project in a location where your account can write files. The launcher also supports folder names containing spaces and UNC network locations.

## Troubleshooting

| Message or symptom | What to do |
|---|---|
| COPY_OS needs Python, and it could not be installed automatically | Check your internet connection and open the launcher again. If it still fails, install Python from [python.org](https://www.python.org/downloads/windows/), then open the launcher again. |
| The download is not a valid Python installer | The file was not opened. Try again on another network; a proxy or filter may be changing downloads. |
| Could not find copy_OS.py | Extract `copy_OS.zip`, then move `start_copy_OS_WINDOWS.bat` into the extracted folder, next to `copy_OS.py`. |
| Could not open the folder | Check that the drive or network share containing the launcher is available. |
| CONFIGURATION ERROR | Check `config.json` for valid JSON and supported English option names. |
| Access denied or network error | Check access to both folders in File Explorer and review the reported path and error. |
| COPY_OS exited with code ... | Read the error shown above the message before closing the window. |
| Broken logo or escape characters | Use an ANSI-capable terminal with a Unicode monospace font, such as Windows Terminal. |

The BAT file has been reviewed for interpreter detection, paths and Windows line endings. The user confirmed the Windows launcher works. Windows path handling is covered by automated tests; real Windows validation of the latest shared path fix remains pending.

Copyright (c) 2026 @moosmassacre <mooshmassacre@mail.com>. MIT License.

