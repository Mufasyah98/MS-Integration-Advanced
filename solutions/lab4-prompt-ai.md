# Lab 4: Pustaka Prompt AI dengan Pengesahan

**Masa:** 20 minit (berpasangan) · **Alat:** Microsoft 365 Copilot Chat atau alat AI lain yang diluluskan organisasi

**Objektif:** Menulis lima prompt berstruktur untuk penyelesaian ERMS, menguji setiap hasil, dan merekod sama ada hasil itu diterima, dibetulkan atau ditolak.

> 🔐 Copilot Chat disediakan tanpa kos tambahan untuk pelan perniagaan yang layak, bergantung kepada tetapan admin. Tanpa lesen berbayar Microsoft 365 Copilot, Copilot Chat menjawab berdasarkan data web dan fail yang anda muat naik, bukan emel atau SharePoint anda.

> ⚠️ **Jangan** tampal data peribadi atau sulit seperti nombor IC, gaji atau kes HR. Terangkan struktur jadual sahaja, atau gunakan data rekaan NovaTrade. Patuhi PDPA 2010 dan polisi AI organisasi anda.

---

## Rangka prompt R-C-T-F-C-E

| Bahagian | Maksud | Contoh |
|---|---|---|
| **R**ole | Peranan AI | Anda pembangun Power Apps kanan. |
| **C**ontext | Platform, jadual, lajur dan jenis data, nama kawalan, had lesen | Aplikasi canvas; jadual Excel tblRequests (RequestID teks, Amount nombor...) |
| **T**ask | Satu hasil yang jelas | Tulis formula Items untuk galMyRequests. |
| **F**ormat | Bentuk jawapan | Blok kod sahaja, kemudian 3 poin penerangan. |
| **C**onstraints | Perkara yang perlu dielakkan | Penyambung standard sahaja; nama sifat kawalan klasik. |
| **E**xamples | Contoh data atau jawapan | Dua baris rekaan dan hasil yang dijangka. |

---

## Langkah demi langkah

### Langkah 1: Buka alat AI

1. Buka Microsoft 365 Copilot Chat dengan **akaun kerja** anda.
2. Pastikan penunjuk perlindungan data perusahaan (ikon perisai) kelihatan.

### Langkah 2: Prompt Power Fx

Salin dan ubah suai prompt ini:

```text
Role: Anda pembangun Power Apps kanan.
Context: Aplikasi canvas, jadual Excel tblRequests (RequestID teks, Title teks,
RequestType teks, RequiredByDate tarikh, Amount nombor). Kawalan klasik:
txtTitle, ddType, dteRequired, txtAmount.
Task: Tulis formula DisplayMode untuk butang Submit. Butang aktif hanya jika
tajuk sekurang-kurangnya 5 aksara, jenis dipilih, tarikh hari ini atau selepas,
dan Amount > 0 jika jenis memerlukan jumlah.
Format: Blok kod, kemudian 3 poin penerangan.
```

**Uji:**
1. Tampal formula dalam **btnSubmit.DisplayMode**.
2. Cuba tajuk 4 aksara: butang sepatutnya kelabu.
3. Cuba tarikh semalam: butang sepatutnya kelabu.

### Langkah 3: Prompt ungkapan Power Automate

```text
Role: Pakar Power Automate.
Context: Dalam Apply to each 'Each_pending' atas baris Excel; SubmittedDate format
ISO 8601; masa Malaysia (UTC+8).
Task: Kira bilangan hari bekerja (Isnin-Jumaat) antara SubmittedDate dan hari ini.
Format: Senaraikan setiap tindakan dengan ungkapan tepat.
Constraints: Tindakan standard sahaja.
```

**Uji:**
- Isnin hingga Isnin berikutnya sepatutnya memberi **5**.
- Hari yang sama sepatutnya memberi **0**.
- Cuti umum tidak dikira. Tanya soalan susulan kepada AI tentang perkara ini.

### Langkah 4: Prompt DAX

```text
Role: Pakar DAX Power BI.
Context: Jadual FactRequests dengan lajur SubmittedDate, L2DecisionDate (tarikh),
RequiresHOD ("Yes"/"No").
Task: Ukuran purata hari kelulusan bagi permohonan yang memerlukan HOD.
Format: DAX sahaja, guna VAR dan DIVIDE.
```

**Uji:**
1. Buka **DAX query view**.
2. Jalankan `EVALUATE { [nama ukuran anda] }`.
3. Bandingkan dengan kiraan manual dalam Excel bagi 2 atau 3 baris.

### Langkah 5: Prompt Power Query M

```text
Role: Pakar Power Query.
Task: Tambah lajur AgeBand daripada [Processing Days]: null = "Open", 0-1, 2-3,
4-5, 6+ hari.
Format: Kod M sahaja dengan contoh penggunaan.
```

**Uji:** Bilangan baris tidak berubah, dan setiap baris mendapat satu kumpulan.

> ⚠️ **Contoh pepijat semantik:** Jika AI mencadangkan `Text.Proper` untuk RequestType, "IT Access" akan menjadi "It Access" dan hubungan dengan DimRequestType akan putus. Kod itu betul dari segi sintaks, tetapi salah untuk data anda.

### Langkah 6: Prompt JSON

```text
Role: Pakar Microsoft Teams.
Task: Tulis JSON Adaptive Card versi 1.4 untuk notifikasi permohonan baharu:
tajuk, FactSet (Jenis, Jumlah, Pemohon) dan butang "Buka dalam ERMS".
Format: JSON sahaja.
```

**Uji:** Tampal dalam [adaptivecards.io/designer](https://adaptivecards.io/designer) dan pilih hos **Microsoft Teams**. Kad sepatutnya dipaparkan tanpa ralat.

---

## Langkah 7: Rekod keputusan

Salin jadual ini ke OneNote atau Word, kemudian isikan:

| # | Prompt (ringkas) | Keputusan (Diterima / Dibetulkan / Ditolak) | Apa yang saya semak atau betulkan |
|---|---|---|---|
| 1 | Power Fx DisplayMode | | |
| 2 | Hari bekerja PA | | |
| 3 | DAX purata HOD | | |
| 4 | M AgeBand | | |
| 5 | JSON Adaptive Card | | |

---

## Senarai semak pengesahan

- [ ] Kod boleh dijalankan tanpa ralat merah.
- [ ] Fungsi wujud untuk bahasa yang betul. Contoh: tiada `VLOOKUP` dalam Power Fx, dan tiada `DATEDIFF(..., WORKDAY)` dalam DAX.
- [ ] Nama jadual, lajur, kawalan dan tindakan sama dengan milik anda.
- [ ] Hasil sama dengan data yang diketahui (rujuk helaian **Checks** dalam dataset).
- [ ] Kes tepi telah diuji: nilai kosong, sifar, huruf besar/kecil dan zon masa.
- [ ] Tiada penyambung premium (contoh HTTP) diperkenalkan.

✅ **Semakan akhir Lab 4:**
- Lima prompt menggunakan rangka R-C-T-F-C-E.
- Setiap hasil telah diuji.
- Sekurang-kurangnya satu kesilapan AI ditemui dan dibetulkan.

---
© 2026 Mufasyah Consultant · mufasyahcons@gmail.com
