# Lab 3: Papan Pemuka Pengurusan (Power BI)

**Masa:** 75 minit · **Fail data:** `ERMS_Analytics_Dataset.xlsx` · **Tarikh snapshot:** 9 Dis 2026

**Objektif:** Membersihkan data, membina model *star schema*, mencipta ukuran KPI dalam DAX dan mereka bentuk papan pemuka satu halaman untuk pengurusan.

**Nilai yang dijangka** (sepanjang 2026, tanpa penapis):

| Jumlah | Lulus | Ditolak | Menunggu | Dibatalkan | Kadar lulus | Purata hari proses | Lewat |
|---|---|---|---|---|---|---|---|
| 780 | 557 | 132 | 58 | 33 | 80.8% | 3.9 | 45 |

---

## Bahagian 1: Sambung ke Excel dalam OneDrive

1. Buka `ERMS_Analytics_Dataset.xlsx` dalam Excel desktop.
2. Klik **File** > **Info** > **Copy path**, kemudian tutup fail.
3. Dalam Power BI Desktop, klik **Home** > **Get data** > **Web**.
4. Tampal URL tadi dan **padam `?web=1`** di hujungnya. Klik **OK**.
5. Pilih **Organizational account** > **Sign in** > **Connect**.
6. Dalam **Navigator**, tandakan jadual berikut (bukan helaian), kemudian klik **Transform Data**:
   - `Requests_Raw`
   - `DimEmployee`
   - `DimDepartment`
   - `DimRequestType`

> 💡 Fail dalam OneDrive boleh di-*refresh* dalam Power BI Service tanpa *gateway*. Fail di pemacu C: memerlukan *gateway* yang diurus oleh admin.

✅ **Semakan:** Power Query Editor dibuka dengan empat pertanyaan (*queries*).

---

## Bahagian 2: Profil data

1. Pilih pertanyaan `Requests_Raw`.
2. Di tab **View**, tandakan **Column quality**, **Column distribution** dan **Column profile**.
3. Di bar status bawah, klik **Column profiling based on top 1000 rows** dan tukar kepada **entire data set**.
4. Perhatikan lima isu dalam data mentah:
   - Department ditulis dalam huruf besar dan ada ruang di hujung
   - nama jenis permohonan tidak seragam
   - Amount disimpan sebagai teks dengan "MYR"
   - RequestID berulang
   - Priority kosong

---

## Bahagian 3: Bersihkan data

Ikut urutan ini, kerana urutan langkah penting.

| Langkah | Tindakan | Di mana |
|---|---|---|
| 1 | Pilih lajur **Department** > **Trim**, kemudian **Capitalize Each Word** | **Transform** > **Format** |
| 2 | Pilih lajur **RequestType** > **Trim** | **Transform** > **Format** |
| 3 | Pada RequestType, gantikan `Expense claim` dengan `Expense Claim` (tandakan **Match entire cell contents**) | Klik kanan > **Replace Values** |
| 4 | Pada RequestType, gantikan `Leave application` dengan `Leave Application` | Klik kanan > **Replace Values** |
| 5 | Pada Amount, gantikan ` MYR` (dengan ruang di depan) dengan kosong | Klik kanan > **Replace Values** |
| 6 | Tukar jenis Amount kepada **Decimal Number** | Ikon jenis pada tajuk lajur |
| 7 | Pada Priority, gantikan `null` dengan `Normal` | Klik kanan > **Replace Values** |
| 8 | Pilih RequestID > **Remove Rows** > **Remove Duplicates** | Tab **Home** |
| 9 | Tukar SubmittedDate, RequiredByDate, L1DecisionDate, L2DecisionDate dan FinalDecisionDate kepada **Date** | Ikon jenis |
| 10 | Namakan semula pertanyaan `Requests_Raw` kepada `FactRequests` | Panel **Queries** |

> 💡 Untuk melihat kod M yang dijana, klik **Home** > **Advanced Editor**. Kod penuh ada dalam [`snippets/power-bi/FactRequests.pq`](../snippets/power-bi/FactRequests.pq).

✅ **Semakan:** Bar status menunjukkan **780 rows**. Klik **Close & Apply**.

---

## Bahagian 4: Jadual tarikh dan hubungan

1. Klik **Modeling** > **New table** dan tampal:

```dax
DimDate =
ADDCOLUMNS(
    CALENDAR(DATE(2026, 1, 1), DATE(2026, 12, 31)),
    "Year", YEAR([Date]),
    "MonthNo", MONTH([Date]),
    "Month", FORMAT([Date], "MMM"),
    "YearMonth", FORMAT([Date], "YYYY-MM")
)
```

2. Pilih jadual `DimDate` > **Table tools** > **Mark as date table** > pilih lajur `Date`.
3. Pilih lajur `Month` > **Column tools** > **Sort by column** > `MonthNo`. Tanpa langkah ini, bulan akan disusun mengikut abjad.
4. Klik **File** > **Options and settings** > **Options** > **Current File** > **Data Load**, kemudian matikan **Auto date/time**.
5. Pergi ke paparan **Model** dan cipta hubungan dengan menyeret lajur:

| Dari (satu) | Ke (banyak) | Aktif |
|---|---|---|
| `DimDate[Date]` | `FactRequests[SubmittedDate]` | Ya |
| `DimDate[Date]` | `FactRequests[FinalDecisionDate]` | Tidak (garis putus-putus) |
| `DimDepartment[Department]` | `FactRequests[Department]` | Ya |
| `DimRequestType[RequestType]` | `FactRequests[RequestType]` | Ya |
| `DimEmployee[Email]` | `FactRequests[EmployeeEmail]` | Ya |

✅ **Semakan:** Semua hubungan jenis **1 : \*** dengan arah **Single**, membentuk rupa bintang.

---

## Bahagian 5: Ukuran KPI (DAX)

1. Klik **Home** > **Enter data**, namakan jadual `_Measures`, kemudian klik **Load**.
2. Pilih `_Measures` > **New measure**. Cipta setiap ukuran di bawah satu demi satu:

```dax
Snapshot Date = DATE(2026, 12, 9)

Total Requests = COUNTROWS(FactRequests)

Approved Requests = CALCULATE([Total Requests], FactRequests[Status] = "Approved")

Rejected Requests = CALCULATE([Total Requests], FactRequests[Status] = "Rejected")

Pending Requests =
CALCULATE([Total Requests], FactRequests[Status] IN {"Pending Manager", "Pending HOD"})

Approval Rate =
DIVIDE([Approved Requests], [Approved Requests] + [Rejected Requests])

Avg Processing Days =
AVERAGEX(
    FILTER(FactRequests, NOT ISBLANK(FactRequests[FinalDecisionDate])),
    DATEDIFF(FactRequests[SubmittedDate], FactRequests[FinalDecisionDate], DAY))

Overdue Requests =
VAR Snap = [Snapshot Date]
RETURN
COUNTROWS(
    FILTER(FactRequests,
        FactRequests[Status] IN {"Pending Manager", "Pending HOD"}
        && NETWORKDAYS(FactRequests[SubmittedDate], Snap) - 1
           > RELATED(DimRequestType[SLA_WorkingDays])))
```

3. Tetapkan format setiap ukuran di **Measure tools** > **Format**:
   - **Whole number** untuk kiraan
   - **Percentage** (1 tempat perpuluhan) untuk Approval Rate
   - **Decimal number** (1 tempat perpuluhan) untuk Avg Processing Days
4. Padam lajur lalai dalam `_Measures`.

> ⚠️ Kadar lulus mesti dikira sebagai **ukuran** daripada jumlah, bukan purata peratusan setiap baris.

---

## Bahagian 6: Bina papan pemuka

1. **Baris atas:** tambah lima visual **Card** untuk Total Requests, Approval Rate, Avg Processing Days, Pending Requests dan Overdue Requests.
2. **Tengah kiri:** tambah **Clustered column chart** dengan:
   - **X-axis:** `DimDate[Month]`
   - **Y-axis:** `[Total Requests]`
3. **Tengah kanan:** tambah **Clustered bar chart** dengan:
   - **Y-axis:** `DimDepartment[Department]`
   - **X-axis:** `[Avg Processing Days]`
   - Susun mengikut nilai: **...** > **Sort axis**
4. **Bawah:** tambah **Table** dengan RequestID, RequestType, Department, SubmittedDate dan Status. Dalam **Filters on this visual**, tapis Status yang bermula dengan `Pending`.
5. **Slicer:** tambah tiga slicer untuk `DimDepartment[Department]`, `DimRequestType[RequestType]` dan `DimDate[Month]`.
6. **Tajuk:** tulis tajuk berbentuk *insight*, contohnya "Jualan dan Operasi mengambil masa paling lama", bukan sekadar "Purata hari mengikut jabatan".

✅ **Semakan:** Kad menunjukkan **780 · 80.8% · 3.9 · 58 · 45**. Memilih jabatan dalam slicer menapis semua visual.

---

## Bahagian 7: Terbitkan

1. Klik **Home** > **Publish** > **My workspace**.
2. Dalam Power BI Service, buka **semantic model** > **Settings** > **Data source credentials** > **Edit credentials** > **OAuth2**.
3. Tetapkan **Scheduled refresh** jika diperlukan.

> 🔐 Dengan lesen Free, anda hanya boleh menerbitkan ke **My workspace** untuk kegunaan sendiri. Untuk berkongsi dengan rakan sekerja, anda dan penonton memerlukan Pro atau PPU, kecuali workspace berada pada kapasiti Premium / Fabric F64+. Jika tiada lesen, simpan fail PBIX atau eksport ke PDF. **Jangan** guna **Publish to web** untuk data dalaman.

---

## Masalah biasa

| Masalah | Punca | Penyelesaian |
|---|---|---|
| (Blank) dalam slicer | Kunci dalam fakta tiada dalam dimensi | Semak langkah Trim dan Capitalize pada Department |
| Jumlah terlalu tinggi | Baris berulang | Pastikan **Remove Duplicates** pada RequestID |
| Bulan tersusun ikut abjad | Tiada *sort by column* | Sort Month mengikut MonthNo |
| DataFormat.Error pada Amount | Teks "MYR" masih ada | Gantikan " MYR" sebelum menukar jenis |
| Refresh gagal dalam Service | Kelayakan belum ditetapkan | Data source credentials > OAuth2 |
| Overdue tidak sama dengan 45 | Menggunakan `TODAY()` | Gunakan ukuran Snapshot Date (9 Dis 2026) |

---

## Lanjutan

- **Halaman Drillthrough:** cipta halaman "Butiran Permohonan" dengan Department sebagai medan *drillthrough*.
- **Kiraan ikut tarikh keputusan:** gunakan hubungan tidak aktif:

```dax
Decided Requests (by decision date) =
CALCULATE([Total Requests],
    USERELATIONSHIP(DimDate[Date], FactRequests[FinalDecisionDate]))
```

- **Row-level security:**
  1. Klik **Modeling** > **Manage roles**.
  2. Cipta peranan HOD dengan penapis `[Department] = "Finance"` pada `DimDepartment`.
  3. Uji dengan **View as**.

---
© 2026 Mufasyah Consultant · mufasyahcons@gmail.com
