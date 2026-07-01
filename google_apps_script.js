// Google Apps Script untuk menerima log data berat galon dari ESP32
//
// Cara Penggunaan:
// 1. Buka Google Sheet tempat Anda ingin menyimpan data.
// 2. Klik menu 'Extensions' -> 'Apps Script'.
// 3. Hapus kode default, lalu salin (copy-paste) seluruh kode di bawah ini.
// 4. Klik ikon Simpan (Save).
// 5. Klik tombol 'Deploy' -> 'New deployment'.
// 6. Pilih tipe 'Web app' (ikon roda gigi).
// 7. Konfigurasi:
//    - Description: "ESP32 Load Cell Logger"
//    - Execute as: "Me (email Anda)"
//    - Who has access: "Anyone" (PENTING! Agar ESP32 bisa mengirim data tanpa login)
// 8. Klik 'Deploy'. Setujui otorisasi jika diminta (klik Advanced -> Go to ... (unsafe) jika muncul peringatan keamanan).
// 9. Salin "Web app URL" yang dihasilkan ke variabel `GSHEET_URL` di kode ESP32.

function doGet(e) {
  try {
    var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();
    
    // Ambil parameter query string dari request
    var timestamp = e.parameter.timestamp;
    var berat = e.parameter.berat;
    var status = e.parameter.status;
    
    // Jika ESP32 tidak mengirimkan timestamp, gunakan waktu server Apps Script (WIB / GMT+7)
    if (!timestamp) {
      var now = new Date();
      timestamp = Utilities.formatDate(now, "GMT+7", "yyyy-MM-dd HH:mm:ss");
    }
    
    if (berat === undefined || status === undefined) {
      return ContentService.createTextOutput(JSON.stringify({
        "status": "ERROR",
        "message": "Parameter 'berat' dan 'status' diperlukan."
      })).setMimeType(ContentService.MimeType.JSON);
    }
    
    // Masukkan data ke baris baru: [Timestamp, Berat (kg), Status]
    sheet.appendRow([timestamp, parseFloat(berat), status]);
    
    return ContentService.createTextOutput(JSON.stringify({
      "status": "SUCCESS",
      "timestamp": timestamp,
      "berat": parseFloat(berat),
      "status_logged": status
    })).setMimeType(ContentService.MimeType.JSON);
    
  } catch (error) {
    return ContentService.createTextOutput(JSON.stringify({
      "status": "ERROR",
      "message": error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  }
}

function doPost(e) {
  // Arahkan request POST ke doGet agar fleksibel
  return doGet(e);
}
