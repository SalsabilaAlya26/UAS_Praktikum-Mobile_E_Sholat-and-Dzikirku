# 📱SHOLAT and DZIKIRKU (Reminder Sholat, Tasbih Digital, dan Doa Harian) – Aplikasi Flutter UAS Mobile Programming  

Aplikasi **SHOLAT and DZIKIRKU (Reminder Sholat, Tasbih Digital, dan Doa Harian)** adalah aplikasi mobile berbasis Flutter yang menyediakan fitur-fitur ibadah harian seperti jadwal salat real-time, doa harian, Al-Qur’an digital, tasbih, tracker ibadah, serta laporan aktivitas.  
Aplikasi ini terhubung dengan beberapa **RESTful API publik** serta Firebase untuk autentikasi dan penyimpanan data real-time.

---

## ✨ Fitur Utama

- 🕌 **Jadwal Salat Real-Time** (Al-Adhan API berbasis lokasi)
- 📖 **Al-Qur’an Digital** (Daftar surah & ayat dari Quran API)
- 🙏 **Doa Harian** (Arab, Latin, dan Terjemahan menggunakan Doa API)
- 🔢 **Tasbih Digital**
- 📝 **Tracker Ibadah Harian**
- 📊 **Laporan Aktivitas Ibadah**
- 🔐 **Login & Register dengan Firebase Authentication**
- ☁️ **Cloud Firestore untuk penyimpanan data pengguna**

---

## 🌐 Daftar Endpoint API yang Digunakan

### **1. Al-Adhan API – Jadwal Salat**
Digunakan untuk mendapatkan jadwal salat berdasarkan latitude & longitude pengguna.

GET https://api.aladhan.com/v1/timings?latitude={lat}&longitude={lon}&method=2

markdown
Copy code

### **2. Quran API – Surah & Ayat**
Daftar seluruh surah:
GET https://api.alquran.cloud/v1/surah

yaml
Copy code

Daftar ayat dalam surah tertentu:
GET https://api.alquran.cloud/v1/surah/{surahNumber}

markdown
Copy code

### **3. Doa API – Doa Harian**
Endpoint untuk mengambil doa harian:
GET https://contoh-dzikir-doa-api/.../doa-harian

markdown
Copy code
(*Sesuaikan dengan endpoint Doa API yang digunakan pada projek Anda*)

### **4. Firebase Cloud Firestore**
Digunakan untuk:
- Menyimpan tracker ibadah  
- Menyimpan laporan ibadah  
- Menyimpan data pengguna berdasarkan UID  

Contoh struktur Firestore:
users/{uid}/tracker/{tanggal}

yaml
Copy code

---

## 🧩 Arsitektur Proyek

Struktur folder utama:

lib/
│
├── pages/ # Semua halaman UI (Home, Shalat, Doa, Quran, Tasbih, Tracker, Report)
├── services/ # API service & Firestore service
├── models/ # Semua model data untuk parsing JSON
├── widgets/ # Reusable component
├── utils/ # Theme, config, helper
└── main.dart # Entry point aplikasi

yaml
Copy code

Arsitektur menggunakan pemisahan:
- **UI Layer**
- **Service Layer (API & Firestore)**
- **Model Layer (Parsing JSON)**
- **State Asynchronous (FutureBuilder & StreamBuilder)**

---

## 💻 Cara Instalasi & Menjalankan Aplikasi

### **1. Clone Repository**
git clone https://github.com/username/repository
cd repository

markdown
Copy code

### **2. Install Dependencies**
flutter pub get

markdown
Copy code

### **3. Setup Firebase**
1. Buka **Firebase Console**  
2. Buat project → Tambahkan aplikasi Android  
3. Download file `google-services.json`  
4. Letakkan di:  
android/app/google-services.json

markdown
Copy code
5. Jalankan konfigurasi:
flutterfire configure

markdown
Copy code

### **4. Jalankan Aplikasi**
flutter run

markdown
Copy code

### **5. Build APK (Optional)**
flutter build apk

yaml
Copy code

---

## 🧪 Teknologi yang Digunakan
- **Flutter 3.x**
- **Dart**
- **Firebase Auth**
- **Firebase Firestore**
- **RESTful API (HTTP GET)**
- **Google Fonts**
- **Bottom Navigation**
- **State Management (FutureBuilder & StreamBuilder)**

---

## 🎯 Tujuan Proyek (UAS Mobile Programming)
- Mengintegrasikan API publik  
- Melakukan HTTP Request & JSON Parsing  
- Menerapkan asynchronous UI (loading-success-error)  
- Menggunakan state management terstruktur  
- Membuat aplikasi Flutter dinamis berbasis real-time data  

---

## 👨‍💻 Developer
Nama: *[SALSABILA ALYA PUTRI WALUYO]*  
NIM: *[230605110015]*  
Kelas: Mobile Programming – E  

---

## 📄 Lisensi
Proyek ini dibuat untuk keperluan akademik.  
Penggunaan untuk pembelajaran diperbolehkan.
