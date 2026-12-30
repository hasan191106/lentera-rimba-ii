# Lentera Rimba II — Jejak Tanpa Nama

Kau terbangun di tepi kali tanpa ingat namamu. Kirana membawa lentera dan sepucuk pesan dari dirimu tujuh tahun silam. Telusuri jejak lonceng yang merampas ingatan di delapan wilayah.

## Mulai di Windows

Unduh **Lentera-Rimba-II-Setup.exe** dari GitHub Releases, lalu klik dua kali untuk membuka layar pemasangan. Ikuti langkahnya sampai selesai. Buka **Lentera Rimba II** dari menu Start atau pintasan desktop. Godot 4.8 sudah disertakan.

Pilih **Pilih pengembara**, lalu gunakan panah dan Enter atau klik gambar role. Pilihan ini juga menentukan satu dari empat slot simpanan. Cerita lama Lentera Rimba dan simpanannya tetap terpisah.

| Role | Serangan biasa | Jurus L |
| --- | --- | --- |
| Assassin | Belati jarak dekat dengan kombo cepat | Melompat ke target dan menebas tiga kali sambil kebal sesaat |
| Fighter | Pedang dengan jangkauan lebar | Menyerang sekeliling dan menyerap nyawa tiap musuh yang terkena |
| Mage | Bola sihir yang meledak saat mengenai musuh | Membekukan kawanan di dekat target. Durasi lebih singkat pada bos |
| Marksman | Panah cepat dari kejauhan | Tujuh panah menembus barisan. Beberapa bisa mengenai satu target dari dekat |

## Kontrol

| Tombol | Fungsi |
| --- | --- |
| WASD atau panah | Bergerak dan memilih menu |
| E atau Enter | Lanjutkan adegan, aktifkan segel, bicara, atau ambil barang |
| J, Spasi, atau klik kiri | Tahan untuk kombo dengan sasaran otomatis. Serangan ketiga lebih kuat |
| K, Shift, atau klik kanan | Mengelak ke arah gerak. Tekan saat penanda serangan merah hampir penuh |
| L | Jurus khusus. Garis di bawah tombol menunjukkan waktu isi ulang |
| Q | Minum ramuan untuk memulihkan 45% nyawa |
| M atau Tab | Peta saat bertarung atau jurnal saat di kemah |
| H | Ubah kesulitan di kemah, layar jeda, atau setelah kalah |
| Esc | Jeda, kembali, atau lewati rangkaian adegan saat ini |
| F dan V | F untuk layar penuh. V untuk efek suara |
| F1 | Lisensi Godot dari menu judul |

## Selesaikan episode pertama

1. Ikuti adegan pembuka. Tahan **J** untuk melawan dua gelombang. Dekati musuh bila menggunakan belati atau pedang.
2. Setelah adegan berikutnya, dekati tiga kristal biru dan tekan **E** pada masing-masing. Setiap kristal melepaskan ledakan yang melukai musuh di dekatnya. Kalahkan juga semua monster yang tersisa.
3. Di kemah, pilih **Lanjutkan cerita**. Jika ingin meningkatkan level, pilih **Berburu monster**. Kamu juga bisa singgah di desa dan menemui Nyi Sari.

## Pertarungan dan perkembangan

- **Petualang** memberi tiga ramuan per tahap. **Ganas** adalah pengaturan awal dengan dua ramuan. **Mimpi buruk** memberi satu ramuan dan melipatgandakan tekanan dari monster. Jumlah ramuan diperbarui saat memulai tahap.
- Tiap episode memuat dua tahap. Beberapa menugaskanmu menjaga lentera atau mengawal Kirana. Tetap di dalam lingkarannya agar ia bergerak. Selesaikan perjalanan dan bersihkan semua gelombang.
- Setiap lima episode ada bos. Saat nyawanya mendekati separuh, ia memanggil bala bantuan. Simpan jurusmu untuk saat itu.
- XP dan emas dari monster tersimpan meski kamu kalah. Berburu bisa diulang tanpa batas. Tingkatkan level hingga 100 dan tempa perlengkapan hingga +20.
- Di desa, Nyi Sari punya delapan titipan yang terbuka seiring kamu mencapai wilayah baru. Kembalikan barang untuk mendapat 80 XP dan 70 emas. Ayu memberi kiat sesuai role.

## Cerita dan penyimpanan

Keempat pengembara berbagi alur utama 40 episode. Tiap role mempunyai prolog, ingatan pribadi di setiap episode, identitas, hubungan, dan dua pilihan epilog sendiri. Jurnal bisa memutar ulang cerita yang telah selesai. Pilihan akhir tersimpan di slot role tersebut.

Progres disimpan per tahap dan setelah hadiah, pembelian, atau misi penting. Menutup game di tengah pertempuran mengulang tahap aktif. Pilihan **Mulai ulang role** meminta konfirmasi dan mengganti progres role yang dipilih. Simpanan dan cadangan ada di `%APPDATA%\Godot\app_userdata\Lentera Rimba II - Jejak Tanpa Nama\`.

## Proyek yang bisa diedit

Impor **game/project.godot** di Godot 4.8 dan tekan **F5**. Tampilan dibuat saat permainan berjalan. Skrip **dunia.gd** mengatur alur, permainan dan adegan. **kanvas.gd** memuat fungsi gambar. **naskah.json** memuat 40 baris cerita dengan urutan judul, pembuka, titik balik, penutup, kemudian memori Assassin, Fighter, Mage, dan Marksman.

Preset Windows memasukkan data JSON. Untuk membuat ulang berkas data dari editor pilih ekspor PCK dengan nama **Lentera Rimba II.pck**. Simpan bersama aplikasi Godot 4.8 Windows yang diberi nama **Lentera Rimba II.exe**.
