# Projek Capstone: Sistem Pengurusan Permohonan Pekerja (ERMS)

**Masa:** 35 minit membina dan menguji, kemudian 20 minit pembentangan · **Prasyarat:** Lab 1 hingga 4 siap

**Objektif:** Menggabungkan semua komponen menjadi satu penyelesaian yang berfungsi dari hujung ke hujung.

| Komponen | Peranan |
|---|---|
| Power Apps | Antara muka |
| Excel Online atau senarai SharePoint sedia ada | Data |
| Power Automate | Aliran kerja |
| Outlook dan Teams | Komunikasi |
| Power BI | Pelaporan |
| AI generatif | Pembantu pembangunan |

---

## Bahagian 1: Semak seni bina

```text
Pekerja ──► Power Apps ──► Data (Excel / SharePoint)
                              │
                              ▼
                       Power Automate ──► Outlook · Teams ──► Pengurus / HOD
                              │
                              ▼
                       Power BI (refresh berjadual) ──► Pengurusan
```

Semak ciri-ciri berikut dalam penyelesaian anda:
- [ ] Satu sumber data sahaja digunakan oleh aplikasi, flow dan laporan.
- [ ] Aplikasi hanya mencipta permohonan dan membatalkannya.
- [ ] Hanya flow yang menukar status dan menulis log audit.
- [ ] Laporan hanya membaca data, tidak menulis.

---

## Bahagian 2: Semak logik kelulusan

Uji setiap baris jadual keputusan ini:

| Keadaan | Laluan | Status akhir | Diuji? |
|---|---|---|---|
| Pengurus menolak | Tamat | Rejected | ☐ |
| Pengurus lulus, jumlah < RM 5,000, bukan IT | Tamat | Approved | ☐ |
| Pengurus lulus, jumlah ≥ RM 5,000 atau IT Access | HOD | Keputusan HOD | ☐ |
| Tiada respons pengurus dalam 3 hari | Eskalasi ke HOD | Keputusan HOD | ☐ |
| Pemohon ialah pengurus | HOD sebagai peringkat 1 | Keputusan HOD | ☐ |
| Dibatalkan semasa menunggu | Abaikan respons | Cancelled | ☐ |

> 💡 Kes jumlah tepat **RM 5,000** mesti ke HOD, kerana peraturannya "lebih besar atau sama dengan".

---

## Bahagian 3: Langkah integrasi

### Langkah 1: Hormati pembatalan

Jika pemohon membatalkan permohonan semasa kelulusan masih berjalan, flow tidak patut menulis ganti status itu.

1. Selepas **L1 approval**, tambah satu lagi **Get a row** dan namakan `Recheck row`.
2. Tambah **Condition**: `outputs('Recheck_row')?['body/Status']` **is not equal to** `Cancelled`.
3. Pindahkan semua tindakan kemas kini ke dalam cabang **True**.

### Langkah 2: Pautan terus dalam emel

1. Dalam Power Apps, klik **...** > **Details** dan salin **Web link** aplikasi anda.
2. Dalam flow, tambah **Compose** bernama `App link`:

```text
concat('<web link aplikasi anda>', '?requestid=', triggerBody()?['text'])
```

3. Dalam badan emel (mod kod HTML), tambah pautan ke permohonan:

```html
<p><a href="@{outputs('App_link')}">Buka permohonan</a></p>
```

✅ **Semakan:** Klik pautan dalam emel. Aplikasi terus membuka skrin `scrDetail` bagi permohonan itu.

### Langkah 3: Sambungkan Power BI kepada data sebenar

1. Dalam Power BI Desktop, klik **Home** > **Transform data** > **Edit parameters**.
2. Tukar **FileUrl** kepada URL fail `ERMS_App_Data_Source.xlsx` anda.
3. Tukar nama jadual daripada `Requests_Raw` kepada `tblRequests` dalam langkah **Source**.
4. Klik **Close & Apply**, kemudian **Refresh**.

✅ **Semakan:** Permohonan ujian yang anda hantar dari aplikasi muncul dalam papan pemuka.

> ⚠️ Fail aplikasi tidak mempunyai isu kualiti data seperti `Requests_Raw`. Jika ada langkah pembersihan yang menghasilkan ralat, padamkan langkah itu.

### Langkah 4: Dokumen penyelesaian dengan bantuan AI

1. Minta AI menghasilkan dokumen penyelesaian satu halaman menggunakan prompt ini:

```text
Role: Penganalisis perniagaan.
Context: Penyelesaian ERMS: Power Apps canvas, Excel Online, Power Automate
(kelulusan 2 peringkat, peringatan), Outlook, Teams, Power BI. Lesen M365
standard, penyambung standard sahaja.
Task: Tulis penerangan penyelesaian satu halaman.
Format: Bahagian: Tujuan dan pengguna; Sumber data dan pemilik; Penyambung;
Flow dan pencetus; Andaian lesen; Had dan langkah seterusnya; Hubungan sokongan.
```

2. Semak dan betulkan hasil AI. Pastikan tiada keperluan rekaan, dan semua had Excel dinyatakan.

### Langkah 5: Latih demo 5 minit

1. Hantar satu permohonan secara langsung dari aplikasi.
2. Luluskan melalui Outlook atau Teams.
3. Tunjukkan status bertukar dalam aplikasi.
4. Refresh dan tunjukkan papan pemuka.

---

## Bahagian 4: Had Excel dan langkah seterusnya

| Had | Kesan | Penyelesaian sebenar |
|---|---|---|
| Fail terkunci, tulisan serentak tidak disyorkan | Ralat apabila ramai pengguna | Senarai SharePoint sedia ada |
| Tidak menyokong *delegation* | Hanya 500 hingga 2,000 baris dinilai | Senarai SharePoint dengan lajur berindeks |
| Saiz fail maksimum 25 MB | Data tidak boleh berkembang | Senarai SharePoint atau Dataverse |
| Kebenaran peringkat fail sahaja | Semua pengguna boleh membaca semua baris | Kebenaran item SharePoint atau Dataverse |

**Laluan migrasi ke senarai SharePoint:**
1. Minta pemilik laman menyediakan senarai mengikut helaian `SharePoint_Schema`.
2. Import baris sedia ada ke dalam senarai.
3. Tukar sumber data aplikasi kepada senarai baharu. Kebanyakan formula kekal sama; tukar nama jadual dan semak lajur Person dan Choice.
4. Tukar pencetus flow kepada **When an item is created**.
5. Indeks lajur Status dan Created apabila senarai melebihi 5,000 item.

---

## Bahagian 5: Rubrik penilaian (20 markah)

| Kriteria | 1–2 markah | 3–4 markah | 5 markah |
|---|---|---|---|
| Kefungsian | Komponen berfungsi secara berasingan | Hujung ke hujung dengan isu kecil | Hujung ke hujung tanpa ralat, kes tepi dikendalikan |
| Kualiti teknikal | Sedikit penamaan atau pengesahan | Penamaan dan pengesahan ada | Ditambah pengendalian ralat dan kesedaran *delegation* |
| Insight | KPI tidak lengkap | KPI betul | KPI betul, reka bentuk jelas, tajuk *insight* |
| Tadbir urus | Tidak dibincangkan | Lesen atau kebenaran diterangkan | Lesen, kebenaran, had data dan laluan migrasi diterangkan |

**12 markah atau lebih** menunjukkan objektif kursus dicapai.

---

## Senarai semak akhir

- [ ] Aplikasi menghantar, menjejak dan membatalkan permohonan.
- [ ] Flow menghantar kepada Pengurus dan HOD mengikut peraturan.
- [ ] Pemohon menerima emel dan mesej Teams dengan pautan terus.
- [ ] Log audit merekod setiap keputusan.
- [ ] Papan pemuka menunjukkan data daripada aplikasi selepas refresh.
- [ ] Dokumen penyelesaian satu halaman siap dan telah disemak.
- [ ] Demo 5 minit telah dilatih.

---
© 2026 Mufasyah Consultant · mufasyahcons@gmail.com
