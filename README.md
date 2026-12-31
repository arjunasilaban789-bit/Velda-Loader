# Velda Loader

Satu loadstring untuk banyak script Roblox.

- **Owner:** Velda Nava - [GitHub](https://github.com/arjunasilaban789-bit)
- **Versi:** 1.0.0
- **Gratis, tidak diperjualbelikan**

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/arjunasilaban789-bit/Velda-Loader/main/Loader.lua"))()
```

Buka UI, pilih game di dropdown, klik **Jalankan script**.

## Cara menambah script baru

1. Simpan script ke `games/namafile.lua`.
2. Tambah entri di `manifest.lua`:

```lua
{
    name = "Nama Game",
    file = "namafile.lua",
    desc = "keterangan singkat",
    placeIds = { 123456789 },
},
```

3. Push. Loader otomatis membaca `manifest.lua`, tidak perlu update `Loader.lua`.

`placeIds` dipakai untuk menandai game yang cocok. Kalau diisi, loader hanya
mau menjalankan script ketika PlaceId saat ini sama.

## Struktur

```
Loader.lua        # UI + pemilih script
manifest.lua      # daftar script
games/tsb.lua     # Velda TSB
lib/              # Fluent, SaveManager, InterfaceManager
```

## Catatan

Butuh executor dengan `loadstring` dan `HttpGet`.
Bebas diubah, tetap cantumkan kredit ke **Velda Nava**.

_Konsekuensi pemakaian script di game adalah tanggungjawab pengguna._
