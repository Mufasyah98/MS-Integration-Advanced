# Lab 1: Aplikasi Pengurusan Permohonan Pekerja (Power Apps)

**Masa:** 50 minit · **Fail data:** `ERMS_App_Data_Source.xlsx`

**Objektif:** Membina aplikasi canvas yang membolehkan pekerja menghantar dan menjejak permohonan. Pengurus pula boleh melihat permohonan yang menunggu kelulusan mereka.

**Skrin yang akan dibina:**

| Skrin | Fungsi |
|---|---|
| `scrHome` | Halaman utama dengan butang navigasi |
| `scrNewRequest` | Borang permohonan baharu |
| `scrMyRequests` | Senarai permohonan saya |
| `scrDetail` | Butiran satu permohonan dan butang batal |
| `scrApprovals` | Permohonan yang menunggu kelulusan (pengurus sahaja) |

---

## Bahagian 1: Cipta aplikasi dan sambung data

1. Buka [make.powerapps.com](https://make.powerapps.com).
2. Klik **+ Create** > **Blank app** > **Blank canvas app**.
3. Namakan aplikasi `ERMS - <nama anda>`, pilih format **Tablet**, kemudian klik **Create**.
4. Di panel kiri, klik ikon **Data** (silinder) > **Add data**.
5. Cari dan pilih **Excel Online (Business)**. Jika diminta, buat sambungan dengan akaun kerja anda.
6. Pilih **OneDrive for Business** > folder `ERMS` > `ERMS_App_Data_Source.xlsx`.
7. Tandakan kelima-lima jadual, kemudian klik **Connect**:
   - `tblRequests`
   - `tblEmployees`
   - `tblDepartments`
   - `tblRequestTypes`
   - `tblApprovalLog`

> 💡 Jika Power Apps bertanya sama ada mahu menambah lajur `__PowerAppsId__`, terima sahaja. Lajur tersembunyi ini membantu penyambung mengemas kini baris.

✅ **Semakan:** Kelima-lima jadual tersenarai dalam panel **Data**.

---

## Bahagian 2: Formula pengguna semasa (App.Formulas)

Formula bernama (*named formulas*) menyimpan maklumat pengguna yang sedang log masuk di satu tempat sahaja.

1. Dalam **Tree view**, klik **App**.
2. Pilih sifat **Formulas** di bar formula, kemudian tampal:

```powerfx
gblUserEmail = Lower(User().Email);
gblMe = LookUp(tblEmployees, Lower(Email) = gblUserEmail);
gblIsManager = !IsBlank(LookUp(tblEmployees, Lower(ManagerEmail) = gblUserEmail));
```

3. Pilih sifat **OnStart** untuk **App**, kemudian tampal:

```powerfx
Concurrent(
    ClearCollect(colTypes, tblRequestTypes),
    ClearCollect(colDepts, tblDepartments)
)
```

4. Klik **...** di sebelah **App** > **Run OnStart** supaya koleksi dimuatkan.

> 💡 Nama anda mungkin tiada dalam `tblEmployees`. Untuk ujian, buka fail Excel dan tukar emel seorang pekerja kepada emel anda. Untuk menguji skrin pengurus, masukkan emel anda dalam lajur **ManagerEmail** bagi seorang pekerja lain. Tutup fail selepas menyunting.

✅ **Semakan:** Tiada ralat merah. Tambah label sementara dengan `Text = gblMe.FullName`, dan nama anda sepatutnya muncul.

---

## Bahagian 3: Bina skrin dan navigasi

1. Tambah empat skrin baharu (**+ New screen** > **Blank**).
2. Namakan kesemua lima skrin: `scrHome`, `scrNewRequest`, `scrMyRequests`, `scrDetail` dan `scrApprovals`.
3. Pada **App**, tetapkan **StartScreen**:

```powerfx
If(!IsBlank(Param("requestid")), scrDetail, scrHome)
```

4. Di `scrHome`, tambah satu label alu-aluan dengan `Text`:

```powerfx
"Selamat datang, " & gblMe.FullName
```

5. Masih di `scrHome`, tambah tiga butang dan tetapkan **OnSelect** setiap satu:

| Butang | OnSelect |
|---|---|
| `btnNew` (Permohonan baharu) | `NewForm(frmRequest); Navigate(scrNewRequest, ScreenTransition.Fade)` |
| `btnMine` (Permohonan saya) | `Navigate(scrMyRequests, ScreenTransition.Fade)` |
| `btnApprovals` (Kelulusan) | `Navigate(scrApprovals, ScreenTransition.Fade)` |

6. Tetapkan sifat **Visible** bagi `btnApprovals` kepada `gblIsManager`.

✅ **Semakan:** Tekan **F5** (Preview). Butang membawa anda ke skrin yang betul. Butang Kelulusan hanya muncul jika anda pengurus.

---

## Bahagian 4: Skrin "Permohonan saya" (galeri)

1. Di `scrMyRequests`, tambah:
   - **Text input** bernama `txtSearch`
   - **Drop down** bernama `ddStatus`
2. Tetapkan `ddStatus.Items`:

```powerfx
["All", "Pending Manager", "Pending HOD", "Approved", "Rejected", "Cancelled"]
```

3. Tambah **Vertical gallery**, namakan `galMyRequests`, dan tetapkan **Items**:

```powerfx
SortByColumns(
    Search(
        Filter(
            tblRequests,
            Lower(EmployeeEmail) = gblUserEmail,
            ddStatus.Selected.Value = "All" || Status = ddStatus.Selected.Value
        ),
        txtSearch.Text,
        Title, RequestID
    ),
    "SubmittedDate",
    SortOrder.Descending
)
```

4. Dalam templat galeri, tetapkan label-label berikut:
   - `ThisItem.RequestID`
   - `ThisItem.Title`
   - `Text(ThisItem.SubmittedDate, "dd mmm yyyy")`
5. Tambah satu label status (`lblStatus`). Tetapkan `Text = ThisItem.Status`, warna teks putih, dan **Fill**:

```powerfx
Switch(
    ThisItem.Status,
    "Approved", RGBA(16, 124, 16, 1),
    "Rejected", RGBA(196, 49, 75, 1),
    "Cancelled", RGBA(97, 97, 97, 1),
    RGBA(185, 138, 0, 1)
)
```

6. Tetapkan **OnSelect** galeri:

```powerfx
Navigate(scrDetail, ScreenTransition.Cover, {locRequest: ThisItem})
```

> ⚠️ Segitiga kuning di bar formula ialah amaran *delegation*. Excel tidak menyokong delegation, jadi hanya 500 baris pertama dinilai. Ini tidak menjadi masalah untuk data latihan yang kecil.

✅ **Semakan:** Permohonan anda tersenarai, yang terbaharu di atas. Carian dan penapis status berfungsi.

---

## Bahagian 5: Borang permohonan baharu

1. Di `scrNewRequest`, tambah **Edit form** dan namakan `frmRequest`.
2. Tetapkan **DataSource** = `tblRequests`.
3. Klik **Edit fields** dan kekalkan medan berikut:
   - Title
   - RequestType
   - RequiredByDate
   - Amount
   - Priority
4. Tambah juga medan RequestID, Status, EmployeeEmail, Department, ManagerEmail dan SubmittedDate. Selepas itu, set **Visible = false** bagi setiap kad tersebut.
5. Untuk setiap kad tersembunyi, klik kad > tab **Advanced** > **Unlock to change properties**. Kemudian tetapkan **Default**:

| Kad | Default |
|---|---|
| RequestID | `"REQ-26-" & Text(CountRows(tblRequests) + 1, "0000")` |
| Status | `"Pending Manager"` |
| EmployeeEmail | `gblUserEmail` |
| Department | `gblMe.Department` |
| ManagerEmail | `gblMe.ManagerEmail` |
| SubmittedDate | `Today()` |

6. Buka kunci kad **RequestType**. Padam kotak teks di dalamnya dan gantikan dengan **Drop down** bernama `ddType`:
   - **Items** = `colTypes`
   - **Value** (medan paparan) = `RequestType`
   - Sifat **Update** kad = `ddType.Selected.RequestType`
7. Tetapkan **Visible** kad **Amount** supaya ia muncul hanya untuk jenis yang memerlukan jumlah:

```powerfx
LookUp(colTypes, RequestType = ddType.Selected.RequestType).AmountRequired = "Yes"
```

> 💡 Nama kotak teks dan pemilih tarikh dalam kad ditetapkan secara automatik (contoh `DataCardValue3`). Tukar nama kepada `txtTitle`, `txtAmount` dan `dteRequired` supaya formula seterusnya berfungsi.

✅ **Semakan:** Medan Amount hilang apabila jenis **Leave Application** dipilih, dan muncul untuk **Expense Claim**.

---

## Bahagian 6: Pengesahan input dan hantar

1. Tambah butang `btnSubmit` dan tetapkan **DisplayMode**:

```powerfx
With(
    {
        needsAmt: LookUp(colTypes, RequestType = ddType.Selected.RequestType).AmountRequired = "Yes",
        amt: Value(txtAmount.Text)
    },
    If(
        Len(Trim(txtTitle.Text)) >= 5 &&
        !IsBlank(ddType.Selected) &&
        dteRequired.SelectedDate >= Today() &&
        (!needsAmt || (IsNumeric(txtAmount.Text) && amt > 0)),
        DisplayMode.Edit,
        DisplayMode.Disabled
    )
)
```

2. Tetapkan **btnSubmit.OnSelect** = `SubmitForm(frmRequest)`.
3. Tetapkan **frmRequest.OnSuccess**:

```powerfx
Set(gblLastRequestID, frmRequest.LastSubmit.RequestID);
Notify("Permohonan " & gblLastRequestID & " berjaya dihantar", NotificationType.Success);
ResetForm(frmRequest);
Navigate(scrMyRequests)
```

4. Tetapkan **frmRequest.OnFailure**:

```powerfx
Notify("Gagal dihantar: " & frmRequest.Error, NotificationType.Error)
```

5. Tambah label merah di bawah tarikh dengan **Visible** = `dteRequired.SelectedDate < Today()` dan teks "Tarikh mesti hari ini atau selepasnya".

✅ **Semakan:** Butang **Submit** kelabu sehingga semua medan wajib diisi dengan betul.

---

## Bahagian 7: Skrin butiran dan batal permohonan

1. Di `scrDetail`, tambah **Display form** bernama `frmDetail`:
   - **DataSource** = `tblRequests`
   - **Item** = `locRequest`
2. Tambah butang `btnCancel` dan tetapkan **DisplayMode** supaya hanya pemohon boleh membatalkan, dan hanya semasa permohonan belum diproses:

```powerfx
If(locRequest.Status = "Pending Manager" &&
   Lower(locRequest.EmployeeEmail) = gblUserEmail,
   DisplayMode.Edit, DisplayMode.Disabled)
```

3. Tetapkan **btnCancel.OnSelect**:

```powerfx
IfError(
    Patch(tblRequests, locRequest, {Status: "Cancelled"}),
    Notify("Gagal membatalkan: " & FirstError.Message, NotificationType.Error),
    Notify("Permohonan dibatalkan", NotificationType.Success); Back()
)
```

4. Tetapkan **scrDetail.OnVisible** untuk menyokong pautan terus dari emel:

```powerfx
If(!IsBlank(Param("requestid")) && IsBlank(locRequest),
   UpdateContext({locRequest: LookUp(tblRequests, RequestID = Param("requestid"))}))
```

5. Tambah butang **Kembali** dengan `OnSelect = Back()`.

✅ **Semakan:** Batalkan satu permohonan ujian. Status bertukar kepada **Cancelled** dalam aplikasi dan dalam fail Excel.

---

## Bahagian 8: Skrin kelulusan (pengurus sahaja)

1. Di `scrApprovals`, tambah galeri `galApprovals` dengan **Items**:

```powerfx
Filter(
    tblRequests,
    Status = "Pending Manager",
    Lower(ManagerEmail) = gblUserEmail
)
```

2. Paparkan RequestID, Title, EmployeeName, RequestType dan Amount dalam templat galeri.
3. Tetapkan **OnSelect** galeri = `Navigate(scrDetail, ScreenTransition.Cover, {locRequest: ThisItem})`.

> 🔐 Menyembunyikan butang **bukan** kawalan keselamatan. Sesiapa yang boleh membuka fail Excel masih boleh melihat semua baris. Keselamatan sebenar ditetapkan pada kebenaran fail atau senarai SharePoint.

✅ **Semakan:** Jika anda ditetapkan sebagai pengurus seorang pekerja, permohonan pekerja itu muncul di sini.

---

## Bahagian 9: Uji, simpan dan terbitkan

1. Hantar dua permohonan ujian:
   - **Expense Claim** berjumlah RM 6,000
   - **Leave Application** (tanpa jumlah)
2. Buka fail Excel dan semak bahawa dua baris baharu muncul dengan emel, jabatan dan pengurus yang betul.
3. Klik **File** > **Save** > **Publish** > **Publish this version**.
4. Untuk berkongsi, klik **Share** dan masukkan nama rakan sekerja.

> 🔐 Berkongsi aplikasi tidak berkongsi data. Rakan anda juga perlukan akses kepada fail Excel atau senarai SharePoint.

✅ **Semakan akhir Lab 1:**
- Permohonan disimpan dengan emel, jabatan dan pengurus yang betul.
- Medan Amount hanya muncul untuk Expense Claim, Purchase Request dan Training Request.
- Warna status betul dalam senarai.

---

## Masalah biasa

| Masalah | Punca | Penyelesaian |
|---|---|---|
| Jadual tidak kelihatan | Data bukan dalam format jadual Excel | Format sebagai jadual (**Home** > **Format as Table**), kemudian sambung semula |
| `gblMe` kosong | Emel anda tiada dalam `tblEmployees` atau huruf besar/kecil berbeza | Tambah emel anda; formula sudah menggunakan `Lower()` |
| "The requested operation is invalid" | Fail sedang dibuka atau dikunci | Tutup fail Excel, tunggu beberapa minit, kemudian cuba semula |
| Tarikh dipaparkan sebagai nombor | Lajur Excel bukan format tarikh | Format lajur sebagai **Date** dan sambung semula |
| "Update property cannot be changed" | Kad masih berkunci | **Advanced** > **Unlock to change properties** |
| Formula `.Text` merah | Menggunakan kawalan *modern* | Tukar `.Text` kepada `.Value` |

> ⚠️ ID `CountRows + 1` hanya sesuai untuk latihan seorang pengguna. Untuk kegunaan sebenar, biarkan flow menjana ID atau gunakan ID item SharePoint.

---
© 2026 Mufasyah Consultant · mufasyahcons@gmail.com
