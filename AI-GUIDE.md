# AI-GUIDE.md - Panduan AI untuk Velda Loader

Dokumen ini untuk AI (atau kamu sendiri) yang mau menambah script baru ke loader.
Baca sekali, langsung paham.

## Data repo

| item | isi |
|---|---|
| Repo | `arjunasilaban789-bit/Velda-Loader` (public) |
| Branch | `main` |
| Lokal | `/root/velda-loader` |
| Remote git | `arjuna` (sudah ada, lihat catatan token di bawah) |
| Loadstring | `loadstring(game:HttpGet("https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main/Loader.lua"))()` |
| Base URL | `https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main` |

> **Token GitHub tidak ditulis di file ini** (repo public). Simpan token di file
> terpisah yang di-gitignore: `AI-TOKEN.md` di folder lokal ini.
> Jangan pernah commit file berisi token.

## Cara kerja loader

1. `Loader.lua` dibuka lewat loadstring.
2. Loader `HttpGet` `manifest.lua` dari Base URL.
3. Manifest berisi daftar script: `name`, `file`, `desc`, `placeIds`.
4. User pilih di dropdown, klik **Jalankan script**.
5. Loader mengambil `games/<file>` lalu `loadstring` dan menjalankannya.

Semua UI ada di `lib/` (Fluent, SaveManager, InterfaceManager), di-host di repo ini.

## Menambah script baru - langkah untuk AI

1. Terima file script `.lua` dari user.
2. Simpan ke `games/<namafile>.lua` (nama file huruf kecil, tanpa spasi).
3. Cek sintaks Luau:
   ```bash
   /tmp/luau-bin/luau-compile --binary games/<namafile>.lua > /dev/null
   ```
4. Tambah entri di `manifest.lua` (contoh):
   ```lua
   {
       name = "Nama Game",
       file = "<namafile>.lua",
       desc = "keterangan singkat",
       placeIds = { 123456789 },
   },
   ```
5. `Loader.lua` tidak perlu diubah kalau script hanya ditambah.
6. Commit dan push:
   ```bash
   git add games/<namafile>.lua manifest.lua
   git commit -m "feat: tambah script <nama>"
   git push arjuna main
   ```
7. Pastikan URL raw baru bisa diakses (HTTP 200) setelah push.

## Aturan

- Jangan ubah `Loader.lua` kecuali memang diminta.
- Kalau user hanya minta scriptnya masuk, jangan ubah kode di dalam script tersebut.
- Jangan push `AI-TOKEN.md` atau file berisi token/kredensial.
- Jangan bikin interaksi berlebihan ke GitHub (rate limit, takut kena banned):
  kerja lokal dulu, push sekali di akhir.
- placeIds: kosongkan `{}` kalau script boleh jalan di game mana saja.
- Nama `name` di manifest adalah label yang muncul di dropdown; `file` harus
  sama persis dengan nama file di `games/`.

## File penting

```
Loader.lua        # UI + pemilih script (jarang diubah)
manifest.lua      # daftar script (diedit tiap tambah script)
games/            # isi script per game
lib/              # Fluent, SaveManager, InterfaceManager
AI-GUIDE.md       # file ini
AI-TOKEN.md       # token GitHub (gitignored, JANGAN di-commit)
```
