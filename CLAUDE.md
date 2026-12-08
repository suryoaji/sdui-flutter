# CLAUDE.md

## Tooling
- Project ini pakai FVM (Flutter 3.29.3, lihat `.fvmrc`): jalankan `fvm flutter ...` / `fvm dart ...`, bukan `flutter` global.
- Android applicationId: `dev.suryoaji.sdui_flutter` (dipakai sebagai appId di Maestro flow).

## UI verification (Maestro MCP)
- Setelah mengubah UI, navigasi, atau flow user: jalankan app di emulator/simulator yang aktif,
  lalu verifikasi perubahan pakai Maestro MCP (inspect_screen / take_screenshot).
- Kalau belum ada emulator/simulator yang menyala, minta saya menyalakannya dulu; jangan lewati verifikasi diam-diam.
- Kalau flow-nya penting, simpan sebagai Maestro flow YAML di folder `.maestro/` supaya bisa dijalankan ulang.
- Untuk perubahan non-UI (refactor, logic, unit test), jangan jalankan Maestro.
