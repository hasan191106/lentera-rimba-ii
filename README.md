# Lentera Rimba II — Jejak Tanpa Nama

**RPG aksi 2D dunia terbuka · Bahasa Indonesia · Windows 64-bit**

Seorang pengembara terbangun di tepi sungai tanpa ingatan. Kirana sudah menunggunya selama tujuh tahun. Satu-satunya petunjuk adalah pesan dari sang pengembara sendiri. *Jangan percaya suaraku.*

**[Unduh installer Windows](https://github.com/hasan191106/lentera-rimba-ii/releases/latest/download/Lentera-Rimba-II-Setup.exe)** · [Semua rilis](https://github.com/hasan191106/lentera-rimba-ii/releases) · [Panduan pemain](game/PANDUAN.md)

![Jembatan dari Kemuning menuju Muara Nila](docs/jembatan.png)

## Dunia terbuka di versi 1.1

Seusai prolog, temui Kirana di tanda emas untuk memulai misi atau susuri jalan ke timur. Semua wilayah terhubung lewat 24 jembatan sejak awal permainan. Menjelang malam, monster mengejar dari jarak lebih jauh dan naik tiga level. Perhatikan level wilayah sebelum menyeberang ke Pusaran Sunyi.

| Peta sembilan wilayah | Jiwa Pusaran |
| --- | --- |
| ![Peta dunia](docs/peta.png) | ![Penjaga Pusaran Sunyi](docs/penjaga.png) |

- Bertarung langsung di jalan, buru sembilan penjaga, dan kumpulkan bonus serangan permanen untuk setiap kemenangan atas penjaga.
- Nyalakan pos lentera untuk beristirahat dan membuka perjalanan cepat. Buka 18 peti, racik ramuan dari bunga bara, atau ikuti delapan titipan Nyi Sari.
- Jalani 40 episode secara berurutan. Misi cerita dan perburuan memakai arena tersendiri. Bos memanggil bala bantuan saat terluka dan melancarkan serangan baru pada seperempat nyawa terakhir.
- Untuk tantangan terberat, tekan **Esc** saat menjelajah, lalu **H** sampai muncul **Mimpi buruk**.

## Instalasi

1. Unduh **Lentera-Rimba-II-Setup.exe** dari tautan di atas.
2. Klik dua kali berkas yang sudah diunduh. Pilih **Lanjut** untuk menentukan folder pemasangan.
3. Pilih apakah ingin membuat pintasan desktop, lalu klik **Instal**.
4. Centang **Mulai bermain** dan klik **Selesai**. Kamu juga bisa membuka game dari menu Start.

Sediakan 180 MB ruang kosong. Godot sudah disertakan dan permainan berjalan secara luring. Installer belum ditandatangani secara digital. Untuk memperbarui versi 1.0, tutup game lalu gunakan folder instalasi yang sama. Slot lama akan dimuat di Kemuning dengan progres cerita dan karakter yang tersimpan.

Untuk menghapus game, buka **Pengaturan Windows → Aplikasi → Aplikasi terinstal → Lentera Rimba II**. Simpanan karakter tetap ada.

## Empat perjalanan

| Role | Gaya bertarung | Petunjuk pertama |
| --- | --- | --- |
| Assassin | Belati dan lompatan bayang | Kontrak yang menjadikan sang penolong sebagai sasaran |
| Fighter | Pedang dan pemulihan nyawa | Perisai retak dengan dua belas goresan |
| Mage | Ledakan es dan serangan area | Suara anak kecil di antara tetes hujan yang membeku |
| Marksman | Tembakan jauh dan hujan panah | Anak panah yang menembus dada tanpa meninggalkan darah |

Setiap role memiliki slot simpanan, prolog, ingatan pribadi di setiap episode, dan dua pilihan akhir. Alur utama mencakup 40 episode di delapan wilayah. Tingkatkan karakter hingga level 100 dengan perburuan berulang, jalankan titipan Nyi Sari, dan hadapi delapan bos.

![Empat pengembara yang bisa dimainkan](docs/role.png)

## Kontrol

| Tombol | Aksi |
| --- | --- |
| WASD atau panah | Bergerak |
| J atau Spasi | Tahan untuk menyerang |
| K atau Shift | Mengelak |
| L dan Q | Jurus dan ramuan |
| E atau Enter | Interaksi dan lanjut cerita |
| M atau Tab | Peta dunia, peta arena, atau jurnal di kemah |
| Panah lalu T di peta dunia | Pindah ke pos aktif di wilayah pilihan |
| Klik kiri atau Del di peta dunia | Pasang atau hapus penanda pribadi |
| Esc | Kemah, jeda, atau lewati adegan |
| H di kemah atau layar jeda | Ganti kesulitan |

## Membuka proyek Godot

Impor `game/project.godot` dengan Godot 4.8 dan tekan **F5**. Cerita ada di `game/naskah.json`. Dunia terbuka ada di `game/jelajah.gd` dan `game/atlas`. Pertarungan dan adegan ada di `game/dunia.gd`.

Untuk menguji proyek dari direktori repositori, jalankan perintah berikut di PowerShell dengan Godot 4.8, Python, dan Pillow. Pengujian menggunakan slot sementara yang terpisah. Peta sudah tersedia di repositori dan bisa dibuat ulang dengan `python tools/landscape.py`.

```powershell
godot --headless --path game --script "$PWD/tools/test_world.gd"
godot --headless --path game --script "$PWD/tools/test_story.gd"
python tools/check_routes.py
```

Simulasi cerita mendatangi tiap titik misi secara langsung. Setelah dua kekalahan, simulasi menurunkan kesulitan dari Ganas ke Petualang untuk tahap tersebut. Pemeriksaan rute menguji keterhubungan lokasi secara terpisah.

## Membuat installer dari kode sumber

Gunakan PowerShell pada Windows 64-bit, Godot 4.8 standar untuk Windows dan NSIS 3 Unicode. Jalankan perintah berikut dari direktori repositori. Sesuaikan lokasi kedua aplikasi dengan instalasi lokal.

```powershell
.\installer\build.ps1 -GodotExe 'D:\Godot\Godot_v4.8-stable_win64.exe' -MakeNsis 'C:\Program Files (x86)\NSIS\makensis.exe'
```

Hasilnya ada di `build/Lentera-Rimba-II-Setup.exe`. Skrip mengimpor aset, mengekspor PCK, menyalin program Godot sebagai runtime, lalu mengemas keduanya bersama panduan dan uninstaller. Aset tampilan installer dapat dibuat kembali dengan `installer/resources.ps1`.

Lisensi Godot dan komponen pihak ketiga tersedia melalui **F1** di layar judul. [Lisensi Godot](https://godotengine.org/license/)
