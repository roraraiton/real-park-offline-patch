# Real Park Offline Patch

A patch for the Windows releases of Real Park 1.02 and 1.05. Supply your own unmodified game executable and installation files. The patcher identifies the supported build automatically.

1. Copy your Real Park installation folder to a writable location. Keep `Real Park.exe`, `d3dx9_42.dll`, and the `Data` directory together.
2. Extract the patch package. From its folder, run the following in PowerShell, substituting the path to your copy of the game.

   ```powershell
   .\Apply-Patch.ps1 'C:\Games\Real Park\Real Park.exe'
   ```

3. Open the generated `Real Park Offline.exe` alongside your game files. Edit **Park time** in 24-hour `HH:MM` format and select **Enter offline**.

The patch opens the offline launcher directly, skips the obsolete firewall dialog, and turns the original Park time display into an editable starting time. The patcher leaves the input executable intact and checks both file hashes. This package contains only the patch, patcher, and instructions.

| Version | Original executable SHA-256 |
| --- | --- |
| 1.02 | `4b4d5f9ac44082fb31298c03eb6a2d5518243400e4eb1d0a32a292d70dc33afd` |
| 1.05 | `9312000b913aee094434cdb89899431178fd095f9f6fd1d2f56cb9dde88ea1bb` |
