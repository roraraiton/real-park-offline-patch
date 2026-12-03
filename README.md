# Real Park Offline Patch

A patch for the Windows release of Real Park 1.02. Supply your own unmodified game executable and installation files.

1. Copy your Real Park installation folder to a writable location. Keep `Real Park.exe`, `d3dx9_42.dll`, and the `Data` directory together.
2. Extract the patch package. From its folder, run the following in PowerShell, substituting the path to your copy of the game.

   ```powershell
   .\Apply-Patch.ps1 'C:\Games\Real Park\Real Park.exe'
   ```

3. Open the generated `Real Park Offline.exe` alongside your game files. Edit **Park time** in 24-hour `HH:MM` format and select **Enter offline**.

The patch opens the offline launcher directly, skips the obsolete firewall dialog, and turns the original Park time display into an editable starting time. The patcher leaves the input executable intact and checks both file hashes. This package contains only the patch, patcher, and instructions.

Supported executable SHA-256

```text
4b4d5f9ac44082fb31298c03eb6a2d5518243400e4eb1d0a32a292d70dc33afd
```
