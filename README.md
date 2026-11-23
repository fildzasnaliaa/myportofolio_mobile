# MyPortfolio Mobile

Aplikasi mobile Flutter untuk portofolio pribadi Fildza Hasnalia Nabila. Aplikasi ini adalah klien mobile dari website portofolio Django (`myportofolio`) dan nantinya akan terhubung ke REST API `/api/v1/` yang dibuat di Tutorial 07 dan Tugas 6.

- **Nama:** Fildza Hasnalia Nabila
- **NPM:** 2506625003
- **Kelas:** PBP A

## Setup

1. Pasang Flutter SDK dan pastikan `flutter --version` bisa dijalankan.
2. Clone repositori ini, lalu masuk ke foldernya:
   ```
   git clone https://github.com/fildzasnaliaa/myportofolio_mobile.git
   cd myportofolio_mobile
   ```
3. Unduh dependensi:
   ```
   flutter pub get
   ```
4. Jalankan aplikasi di Chrome:
   ```
   flutter run -d chrome
   ```
5. Cek kualitas kode:
   ```
   flutter analyze
   ```

## Progres Mingguan

- **Tutorial 08:** setup Flutter, membuat proyek, memisahkan `menu.dart` dari `main.dart`, membuat `InfoCard` dan `ItemCard`.
- **Tugas 7:** mengganti data contoh dengan identitas sendiri, membuat tombol Lihat Experience, Tambah Experience, dan Logout dengan warna berbeda, serta membuat halaman bisa di-scroll agar tidak overflow di layar pendek.
- **Tutorial 09:** menambahkan drawer navigasi, halaman form Tambah Proyek dengan validasi dan pop-up, navigasi dari tombol, serta memisahkan file ke folder `screens/` dan `widgets/`.
- **Tugas 8:** menambahkan halaman form Tambah Experience (`screens/experience_form.dart`) dengan validasi dan date picker, yang bisa dibuka dari kartu aksi di halaman utama maupun dari menu Add Experience di drawer.

### Tugas 7

1. **Widget tree dan hubungan parent-child**
Di Flutter, seluruh tampilan disusun dari widget yang saling bersarang dan membentuk struktur pohon (widget tree). Widget paling atas (root) adalah `MyApp`, di bawahnya `MaterialApp`, lalu `Scaffold`, dan seterusnya sampai widget terkecil seperti `Text` dan `Icon`. Sebuah widget induk (parent) membungkus satu widget anak (lewat properti `child`) atau beberapa anak (lewat `children`). Parent menentukan batas ukuran (constraints) untuk anaknya, anak menentukan ukurannya sendiri di dalam batas itu, lalu parent mengatur posisi anak tersebut. Contohnya di aplikasi ini, `Row` adalah parent dari tiga `InfoCard` dan menyusunnya sejajar secara horizontal. Data juga mengalir dari atas ke bawah, misalnya `ItemCard` menerima objek `ItemHomepage` dari `MyHomePage`, dan tema dari `MaterialApp` bisa diakses oleh widget di bawahnya lewat `Theme.of(context)`.

2. **Widget yang digunakan**
- `MaterialApp`: root aplikasi yang menyediakan tema, judul, dan halaman awal (`home`).
- `Scaffold`: kerangka halaman yang menyediakan tempat untuk `AppBar`, `body`, dan `SnackBar`.
- `AppBar`: bar di bagian atas halaman yang menampilkan judul "MyPortfolio".
- `Text`: menampilkan teks, misalnya judul, isi kartu, dan nama tombol.
- `SingleChildScrollView`: membuat isi halaman bisa di-scroll sehingga tidak overflow di layar yang pendek.
- `Padding`: memberi jarak di sekitar sebuah widget.
- `Column`: menyusun widget secara vertikal.
- `Row`: menyusun widget secara horizontal, dipakai untuk tiga `InfoCard`.
- `SizedBox`: memberi jarak kosong dengan ukuran tertentu.
- `Card`: wadah dengan bayangan (elevation) untuk tampilan `InfoCard`.
- `Container`: mengatur lebar dan padding isi kartu.
- `GridView.count`: menampilkan tombol dalam bentuk kisi 3 kolom.
- `Material`: memberi warna latar dan sudut melengkung pada `ItemCard`, sekaligus menjadi permukaan untuk efek sentuh.
- `InkWell`: membuat kartu bisa ditekan dan menampilkan efek ripple.
- `Center`: menempatkan isi kartu tombol di tengah.
- `Icon`: menampilkan ikon pada tiap tombol.
- `SnackBar`: notifikasi singkat di bawah layar saat tombol ditekan, ditampilkan lewat `ScaffoldMessenger`.
- `InfoCard` dan `ItemCard`: widget buatan sendiri (custom) untuk kartu identitas dan kartu tombol aksi.

3. **Fungsi MaterialApp**
`MaterialApp` adalah widget pembungkus yang menyiapkan semua yang dibutuhkan aplikasi bergaya Material Design: tema warna (`ThemeData`), sistem navigasi antarhalaman (`Navigator`), `ScaffoldMessenger` untuk SnackBar, pengaturan bahasa, dan judul aplikasi. Widget ini dipakai sebagai root karena banyak widget Material lain bergantung pada hal-hal yang disediakannya. Misalnya `Scaffold` butuh `ScaffoldMessenger` untuk menampilkan SnackBar, dan `Theme.of(context)` di `AppBar` hanya bisa membaca tema kalau di atasnya ada `MaterialApp`. Dengan menaruhnya di paling atas, semua widget di bawahnya otomatis mendapat akses ke tema dan fitur tersebut.

4. **StatelessWidget vs StatefulWidget**
`StatelessWidget` adalah widget yang tampilannya hanya bergantung pada data yang diberikan saat dibuat dan tidak berubah selama widget itu hidup. `StatefulWidget` punya objek `State` terpisah yang bisa menyimpan data yang berubah, lalu memperbarui tampilan dengan memanggil `setState()`. Pilih `StatelessWidget` kalau tampilannya statis, seperti halaman menu di tugas ini yang hanya menampilkan identitas dan tombol tetap. Pilih `StatefulWidget` kalau ada data yang berubah karena interaksi atau waktu, misalnya penghitung, isian form, checkbox, atau data yang dimuat dari API. Karena itu `MyHomePage` diubah dari Stateful menjadi Stateless: counter bawaan Flutter sudah tidak dipakai, sehingga tidak ada state yang perlu disimpan.

5. **BuildContext**
`BuildContext` adalah penanda posisi sebuah widget di dalam widget tree. Lewat `context`, sebuah widget bisa mencari dan memakai data dari widget di atasnya. Setiap metode `build(BuildContext context)` menerima context ini dari Flutter. Di proyek ini, `context` dipakai untuk `Theme.of(context).colorScheme.primary` (mengambil warna tema untuk `AppBar`), `MediaQuery.of(context).size.width` (mengambil lebar layar untuk menentukan lebar `InfoCard`), dan `ScaffoldMessenger.of(context)` (menampilkan SnackBar). Context ini penting karena hasilnya bergantung pada posisi widget. Context yang posisinya berada di atas `MaterialApp` tidak akan menemukan tema atau `ScaffoldMessenger`.

6. **Hot reload vs hot restart**
Hot reload (tekan `r` di terminal) menyuntikkan kode yang baru diubah ke aplikasi yang sedang berjalan, lalu membangun ulang widget tree tanpa menghapus state. Hasilnya muncul dalam hitungan detik, dan data yang sedang tampil (misalnya isian form) tetap ada. Hot restart (tekan `R`) memulai ulang aplikasi dari `main()` sehingga semua state kembali ke awal, tapi tetap lebih cepat daripada menjalankan ulang dari nol. Hot reload tidak cukup ketika perubahan menyentuh hal yang hanya dijalankan sekali saat aplikasi dimulai, misalnya isi fungsi `main()`, nilai awal variabel global atau `static`, isi `initState()`, atau perubahan sebuah widget dari Stateless menjadi Stateful. Untuk itu perlu hot restart. Full restart (hentikan dengan `q` lalu `flutter run` lagi) dibutuhkan ketika menambah package baru di `pubspec.yaml`, mengubah aset, atau mengubah kode native di folder `android/` maupun `ios/`.

### Tugas 8

1. **`Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`**

`Navigator` menyimpan halaman dalam bentuk tumpukan (stack). Ketiga metode ini berbeda dalam cara mengubah tumpukan tersebut:
- `Navigator.push()` menaruh halaman baru di atas halaman yang sedang dibuka. Halaman lama tetap tersimpan, jadi pengguna bisa kembali lewat tombol back.
- `Navigator.pushReplacement()` mengganti halaman yang sedang dibuka dengan halaman baru. Halaman lama dikeluarkan dari stack, jadi tombol back tidak akan kembali ke sana.
- `Navigator.pop()` menutup halaman atau dialog paling atas, lalu kembali ke yang ada di bawahnya.

Kartu aksi **Tambah Experience** di halaman utama membuka form dengan `Navigator.push()` (di `widgets/project_card.dart`):

```dart
} else if (item.name == "Tambah Experience") {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const ExperienceFormPage()),
  );
}
```

Saya memilih `push()` karena form ini dibuka dari halaman utama, dan setelah selesai mengisi, pengguna wajar ingin kembali ke halaman utama lewat tombol back.

Opsi **Home** di drawer memakai `Navigator.pushReplacement()` dengan `MyHomePage()` sebagai tujuan (di `widgets/left_drawer.dart`). Saat pengguna berada di form lalu menekan **Home**, halaman form diganti dengan halaman utama. Kalau drawer memakai `push()`, setiap perpindahan menu akan menumpuk halaman baru di stack, sehingga tombol back harus ditekan berkali-kali. `Navigator.pop()` sendiri dipakai di tombol **OK** pada pop-up untuk menutup dialog setelah data ditampilkan.

2. **Konsistensi struktur halaman dengan `Scaffold`, `AppBar`, dan `Drawer`**

Ketiga halaman (halaman utama, form proyek, dan form Experience) memakai susunan yang sama:

```dart
return Scaffold(
  appBar: AppBar(...),
  drawer: const LeftDrawer(),
  body: ...,
);
```

`Scaffold` menjadi kerangka halaman, `AppBar` selalu menampilkan judul halaman di posisi yang sama, dan `Drawer` selalu bisa dibuka dari ikon menu di kiri atas. Karena pola ini sama di semua halaman, pengguna tidak perlu belajar ulang cara bernavigasi setiap kali pindah halaman. Drawer juga dibuat sebagai satu widget terpisah, `LeftDrawer`, di `widgets/left_drawer.dart`. Saat menambahkan menu **Add Experience**, saya cukup mengubah satu file itu dan menu baru langsung muncul di semua halaman.

Contoh warna tema yang dipakai di lebih dari satu halaman adalah `colorScheme.primary`. Warna ini dihasilkan dari `seedColor: Colors.indigo` di `main.dart`, lalu dipakai untuk `AppBar` di halaman utama (`menu.dart`) serta `AppBar` dan tombol **Simpan** di form Experience (`experience_form.dart`):

```dart
backgroundColor: Theme.of(context).colorScheme.primary,
```

Karena warnanya diambil dari tema dan tidak ditulis langsung, cukup mengganti `seedColor` di `main.dart` untuk mengubah warna di semua halaman sekaligus.

3. **Pemilihan tata letak form**

Isian form Experience disusun dengan `Column` karena urutannya dibaca dari atas ke bawah, mengikuti urutan data pengalaman: judul, deskripsi, kategori, thumbnail, tanggal mulai, status masih berlangsung, tanggal selesai, lalu tombol **Simpan**. Saya memakai `crossAxisAlignment: CrossAxisAlignment.stretch` supaya setiap isian dan tombol memakai lebar penuh. Hasilnya, ujung kiri dan kanan semua isian sejajar, dan tombol **Simpan** jadi besar serta mudah ditekan.

Widget pengatur jarak yang dipakai:
- `padding: EdgeInsets.all(16.0)` pada `SingleChildScrollView`, supaya form tidak menempel ke tepi layar.
- `SizedBox(height: 12)` di antara isian, supaya jaraknya rata dan pesan error merah di bawah satu isian tidak terlihat menempel dengan isian berikutnya.
- `SizedBox(height: 20)` sebelum tombol **Simpan**, supaya tombol terpisah jelas dari isian terakhir.

Widget penggulirnya adalah `SingleChildScrollView` yang membungkus seluruh `Column`. Form ini cukup panjang, apalagi saat pesan error muncul di beberapa isian sekaligus, sehingga tinggi form bisa melebihi tinggi layar. Saya mengujinya dengan menekan **Simpan** saat semua isian kosong: semua pesan error muncul, dan bagian bawah form tetap bisa dijangkau dengan scroll tanpa error overflow. Tanpa `SingleChildScrollView`, kondisi ini akan memunculkan pesan "BOTTOM OVERFLOWED" seperti yang pernah terjadi di halaman utama pada Tugas 7. Hal yang sama juga berlaku di ponsel ketika keyboard muncul dan mengurangi ruang layar.

4. **Peran `GlobalKey<FormState>`, `validator`, dan `validate()`**

Ketiganya bekerja sama saat tombol **Simpan** ditekan:
- `GlobalKey<FormState>` (`_formKey`) dipasang pada widget `Form`. Kunci ini memberi akses ke state form dari luar, misalnya dari fungsi tombol **Simpan**.
- `validator` dipasang di setiap `TextFormField`. Fungsi ini mengembalikan pesan error jika input tidak sesuai, atau `null` jika input valid.
- `validate()` menjalankan semua `validator` di dalam form sekaligus, menampilkan pesan error di bawah isian yang salah, lalu mengembalikan `true` hanya jika semuanya valid.

Di form Experience, pop-up hanya ditampilkan jika `validate()` bernilai `true`:

```dart
void _submit() {
  if (!_formKey.currentState!.validate()) return;
  showDialog(...);
}
```

Contoh nilai yang ditolak adalah URL thumbnail `www.google.com`. Nilai ini ditolak karena validator mengecek bahwa URL harus diawali `http://` atau `https://` dan punya nama host:

```dart
final uri = Uri.tryParse(text);
final isValid = uri != null &&
    (uri.scheme == 'http' || uri.scheme == 'https') &&
    uri.host.isNotEmpty;
```

Contoh lain yang saya uji: judul yang hanya berisi spasi tetap ditolak karena dicek dengan `trim()`, dan tanggal selesai 10/11/2026 ditolak karena lebih awal dari tanggal mulai 15/11/2026.

Memilih jenis input atau papan ketik saja belum cukup. Isian URL memakai `keyboardType: TextInputType.url`, tetapi itu hanya mengubah tampilan keyboard di ponsel (misalnya memunculkan tombol `/` dan `.com`). Pengguna tetap bisa mengetik teks apa pun, dan di browser keyboard-nya tidak berubah sama sekali. Begitu juga dengan date picker: isiannya memang pasti berupa tanggal, tetapi date picker tidak tahu hubungan antara tanggal mulai dan tanggal selesai. Aturan seperti "tanggal selesai tidak boleh sebelum tanggal mulai" hanya bisa dicek oleh `validator`.

## AI Disclosure

- **Tools:** Claude, sebagai asisten pengembangan.
- **Strategi:** ketika ada tampilan yang bermasalah, saya mengirimkan screenshot-nya untuk mencari tahu penyebabnya, lalu mencari solusi yang tetap mempertahankan struktur widget dari Tutorial 08. Contohnya saat muncul tampilan "BOTTOM OVERFLOWED" di Chrome, yang kemudian diatasi dengan `SingleChildScrollView`.
- **Keterbatasan AI:** AI tidak bisa menjalankan Flutter, sehingga tidak bisa melihat tampilan akhir atau memastikan kode benar-benar berjalan. Saran yang diberikan juga tidak selalu sesuai konteks tugas, jadi tetap perlu dicocokkan dengan instruksi tutorial dan soal.
- **Perbaikan dan verifikasi manual:** masalah overflow saya temukan sendiri saat menjalankan aplikasi di Chrome. Setelah perbaikan, saya mengecek ulang data di `InfoCard`, warna tiap tombol, dan pesan SnackBar satu per satu, lalu memastikan `flutter analyze` tidak menemukan masalah.
- **Tugas 8:** AI digunakan sebagai alat bantu untuk memeriksa kode, mengidentifikasi error atau kendala yang muncul, serta memberikan saran koreksi dan perbaikan. Saya mencocokkan field pada form dengan model `Experience` di Django (`title`, `description`, `category`, `thumbnail`, `started_at`, dan `ended_at`). Saya juga menguji beberapa kondisi di Chrome, seperti mengirim form dalam keadaan kosong, memasukkan judul yang hanya berisi spasi, menggunakan URL tanpa `https://`, serta memilih tanggal selesai yang lebih awal dari tanggal mulai. Dari pengujian tersebut, saya memastikan validasi berjalan sesuai ketentuan. Saya juga memeriksa bahwa spasi di awal judul dirapikan menggunakan `trim()` saat ditampilkan di pop-up dan date picker membatasi pilihan tanggal hingga hari ini. Selain itu, saya menyadari bahwa form ini belum terhubung ke API Django sehingga data yang ditampilkan pada pop-up belum benar-benar tersimpan.