# Lab 2: Aliran Kelulusan Berbilang Peringkat (Power Automate)

**Masa:** 45 minit · **Prasyarat:** Lab 1 siap

**Objektif:** Sambungkan aplikasi ERMS kepada flow yang:
- menghantar permohonan kepada Pengurus, dan kepada Ketua Jabatan (HOD) bila perlu
- mengemas kini status dalam data
- memaklumkan pemohon melalui Outlook dan Teams
- merekod setiap keputusan dalam log audit

**Peraturan perniagaan:**
- **Peringkat 1:** pengurus pemohon meluluskan semua permohonan.
- **Peringkat 2 (HOD):** diperlukan jika **Amount ≥ RM 5,000** atau jenis permohonan ialah **IT Access / Equipment**.
- **Tamat masa:** jika pengurus tidak membalas dalam **3 hari**, permohonan dinaikkan kepada HOD.

---

## Bahagian 1: Cipta flow dari aplikasi

1. Buka aplikasi ERMS dalam mod edit.
2. Di panel kiri, klik ikon **Power Automate** > **Create new flow** > **Create from blank**.
3. Klik pencetus **Power Apps (V2)** > **Add an input** > **Text**, dan namakan input `RequestID`.
4. Namakan flow `ERMSRequestApproval` (tanpa jarak) di bahagian atas.
5. Tambah tindakan **Respond to a PowerApp or flow**:
   - **Add an output** > **Text**
   - Nama: `status`
   - Nilai: `Submitted`

> 💡 Tindakan Respond diletakkan awal supaya aplikasi tidak menunggu sehingga kelulusan selesai. Flow terus berjalan selepas membalas.

---

## Bahagian 2: Ambil data permohonan

1. Tambah tindakan Excel Online (Business) **Get a row** dan tetapkan:
   - **Location:** OneDrive for Business
   - **File:** `ERMS_App_Data_Source.xlsx`
   - **Table:** `tblRequests`
   - **Key Column:** `RequestID`
   - **Key Value:** pilih `RequestID` daripada kandungan dinamik pencetus
2. Klik **...** > **Rename** dan namakan tindakan `Get request row`.
3. Buka **Advanced parameters** dan tetapkan **DateTime Format = ISO 8601**.
4. Tambah tindakan **Compose** bernama `NeedsHOD`, kemudian masukkan ungkapan ini dalam editor **fx**:

```text
or(
  greaterOrEquals(float(coalesce(outputs('Get_request_row')?['body/Amount'], 0)), 5000),
  equals(outputs('Get_request_row')?['body/RequestType'], 'IT Access / Equipment')
)
```

> ⚠️ Namakan semula tindakan **sebelum** menulis ungkapan. Jarak dalam nama menjadi garis bawah, jadi `Get request row` dirujuk sebagai `outputs('Get_request_row')`.

✅ **Semakan:** Simpan dan uji flow (**Test** > **Manually**) dengan RequestID sedia ada, contohnya `REQ-26-0001`. Output `NeedsHOD` ialah `true` atau `false`.

---

## Bahagian 3: Kelulusan Peringkat 1 (Pengurus)

1. Tambah tindakan **Start and wait for an approval** dan namakan `L1 approval`. Tetapkan:
   - **Approval type:** Approve/Reject - First to respond
   - **Title:** `concat('Permohonan ', triggerBody()?['text'], ': ', outputs('Get_request_row')?['body/Title'])`
   - **Assigned to:** `ManagerEmail` daripada Get request row
   - **Details:** jenis, jumlah (RM) dan nama pemohon
2. Klik **...** > **Settings** > **Timeout** dan masukkan `P3D` (format ISO 8601 untuk 3 hari).
3. Tambah **Condition** dan tetapkan:
   - Nilai kiri: `body('L1_approval')?['outcome']`
   - Operator: **is equal to**
   - Nilai kanan: `Approve`

---

## Bahagian 4: Cabang Ditolak (False)

Dalam cabang **False**, tambah empat tindakan ini:

1. **Update a row** (Excel), kunci RequestID, dengan nilai berikut:

| Lajur | Nilai |
|---|---|
| Status | `Rejected` |
| CurrentLevel | `Closed` |
| L1Decision | `Rejected` |
| L1DecisionDate | `convertTimeZone(utcNow(), 'UTC', 'Singapore Standard Time', 'yyyy-MM-dd')` |
| FinalDecisionDate | ungkapan yang sama |
| ApproverComments | `coalesce(first(body('L1_approval')?['responses'])?['comments'], '-')` |

2. **Send an email (V2)** kepada `EmployeeEmail`:
   - Subjek: `concat('[ERMS] ', triggerBody()?['text'], ' Rejected')`
3. **Post message in a chat or channel**:
   - **Post as:** Flow bot
   - **Post in:** Chat with Flow bot
   - **Recipient:** emel pemohon
4. **Add a row into a table** dalam `tblApprovalLog`:
   - LogID, RequestID, Level = `Manager`, Approver, Decision = `Rejected`, DecisionDate, Comments

---

## Bahagian 5: Cabang Diluluskan (True)

1. Dalam cabang **True**, tambah **Condition** kedua: `outputs('NeedsHOD')` **is equal to** `true`.
2. **Jika False (tidak perlu HOD):** ulang empat tindakan Bahagian 4, tetapi gunakan `Approved` sebagai Status dan L1Decision.
3. **Jika True (perlu HOD):**
   1. **Update a row**: Status = `Pending HOD`, CurrentLevel = `HOD`, L1Decision = `Approved`, L1DecisionDate = tarikh hari ini.
   2. **Add a row into a table** dalam log: Level = `Manager`, Decision = `Approved`.
   3. **Start and wait for an approval** bernama `L2 approval`, diberikan kepada `HODEmail`.
   4. **Update a row**:
      - Status = `if(equals(body('L2_approval')?['outcome'], 'Approve'), 'Approved', 'Rejected')`
      - L2Decision dan L2DecisionDate
      - FinalDecisionDate
      - CurrentLevel = `Closed`
   5. Hantar emel dan mesej Teams kepada pemohon, kemudian tambah baris log dengan Level = `HOD`.

> ⚠️ Pastikan semua tulisan ke Excel berlaku satu demi satu. Jangan letakkan tindakan Excel dalam cabang selari, kerana fail boleh terkunci (ralat 409).

✅ **Semakan:** Struktur flow anda kelihatan seperti ini:

```text
Get request row → NeedsHOD → L1 approval → Outcome?
  ├─ Reject  → kemas kini, emel, Teams, log
  └─ Approve → Perlu HOD?
       ├─ Tidak → kemas kini, emel, Teams, log
       └─ Ya    → Pending HOD → L2 approval → kemas kini, emel, Teams, log
```

---

## Bahagian 6: Pengendalian ralat (Try / Catch)

1. Klik **+** selepas tindakan Respond > **Add an action** > **Scope**, dan namakan `Try`.
2. Seret tindakan dari **Get request row** hingga akhir ke dalam Scope `Try`.
3. Tambah Scope kedua selepas `Try` dan namakan `Catch`.
4. Pada `Catch`, klik **...** > **Settings** > **Run after**:
   - Tandakan **has failed** dan **has timed out**
   - Nyahtanda **is successful**
5. Dalam `Catch`, tambah **Filter array**:
   - **From:** `result('Try')`
   - Keadaan (mod lanjutan): `@equals(item()?['status'], 'Failed')`
6. Tambah **Send an email (V2)** kepada diri anda. Dalam badan emel, masukkan mesej ralat:

```text
first(body('Filter_array'))?['error']?['message']
```

7. Tambah tindakan **Terminate** dengan **Status: Failed**. Run masih ditanda gagal dalam sejarah, tetapi anda sudah dimaklumkan.

---

## Bahagian 7: Panggil flow dari aplikasi

1. Simpan flow dan kembali ke Power Apps. Flow `ERMSRequestApproval` kini muncul dalam panel **Power Automate**.
2. Kemas kini **frmRequest.OnSuccess**:

```powerfx
Set(gblLastRequestID, frmRequest.LastSubmit.RequestID);
Set(gblFlowResult, ERMSRequestApproval.Run(gblLastRequestID));
Notify("Permohonan " & gblLastRequestID & ": " & gblFlowResult.status, NotificationType.Success);
ResetForm(frmRequest);
Navigate(scrMyRequests)
```

> 💡 Jika anda mengubah input flow, buang flow daripada panel Power Automate dalam aplikasi dan tambah semula. Jika tidak, aplikasi akan memaparkan ralat "invalid number of arguments".

---

## Bahagian 8: Uji hujung ke hujung

1. Pastikan emel anda ialah **ManagerEmail** dan **HODEmail** bagi pekerja ujian, supaya anda boleh meluluskan kedua-dua peringkat sendiri.
2. Hantar dua permohonan dari aplikasi:
   - **Leave Application**: hanya peringkat Pengurus
   - **Purchase Request** berjumlah RM 6,200: Pengurus kemudian HOD
3. Luluskan melalui emel Outlook, atau melalui aplikasi **Approvals** dalam Teams.
4. Semak keputusan di tiga tempat:
   - **Run history** flow
   - jadual `tblRequests`
   - jadual `tblApprovalLog`

✅ **Semakan akhir Lab 2:**
- Status bertukar kepada **Approved** atau **Rejected** dalam jadual.
- Pemohon menerima emel dan mesej Teams.
- Satu baris log ditulis bagi setiap keputusan.

---

## Lanjutan: flow peringatan berjadual

1. Cipta **Scheduled cloud flow**:
   - setiap minggu, Isnin hingga Jumaat, jam 08:00
   - zon masa **(UTC+08:00) Kuala Lumpur, Singapore**
2. Tambah **List rows present in a table** (`tblRequests`, **DateTime Format = ISO 8601**).
3. Tambah **Filter array** untuk permohonan yang tertangguh 2 hari atau lebih:

```text
@and(
  startsWith(item()?['Status'], 'Pending'),
  greaterOrEquals(div(sub(ticks(utcNow()), ticks(item()?['SubmittedDate'])), 864000000000), 2)
)
```

4. Tambah **Apply to each** (namakan `Each_reminder`) ke atas hasil penapis, dan hantar mesej Teams kepada pelulus semasa:

```text
if(equals(item()?['CurrentLevel'], 'HOD'), item()?['HODEmail'], item()?['ManagerEmail'])
```

5. Tambah **Condition** dengan ungkapan di bawah. Jika `true`, hantar emel eskalasi kepada HOD:

```text
greater(div(sub(ticks(utcNow()), ticks(items('Each_reminder')?['SubmittedDate'])), 864000000000), 3)
```

---

## Masalah biasa

| Masalah | Punca | Penyelesaian |
|---|---|---|
| InvalidTemplate ... expression | Nilai kosong (null) | Gunakan `?[ ]` dan `coalesce()` |
| Flow violates a data policy | Polisi DLP organisasi | Gunakan penyambung yang dibenarkan; hubungi admin |
| Ralat 409 / fail terkunci | Fail dibuka atau tulisan serentak | Tutup fail; tulis satu demi satu; cuba semula |
| Kelulusan tidak tiba | Emel pelulus salah, atau persekitaran baru disediakan | Semak medan **Assigned to**; kelulusan pertama mungkin mengambil beberapa minit |
| Tarikh menjadi nombor | DateTime Format belum ditetapkan | Tetapkan **ISO 8601** pada tindakan Excel |
| Aplikasi: invalid number of arguments | Input flow berubah | Buang dan tambah semula flow dalam aplikasi |

> 🔐 Approvals, Outlook, Teams dan Excel Online (Business) ialah penyambung standard. Jika mesej Teams disekat oleh polisi, gunakan emel sahaja.

---
© 2026 Mufasyah Consultant · mufasyahcons@gmail.com
