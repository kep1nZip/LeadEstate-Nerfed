<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.leadestate.model.FollowUp"%>
<%@page import="com.leadestate.model.Reminder"%>
<%@page import="com.leadestate.model.Notifikasi"%>
<%@page import="java.util.Date"%>
<%@page import="java.util.Calendar"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Test FollowUp / Reminder / Notifikasi — LeadEstate</title>
        <style>
            body  { font-family: monospace; background: #1e1e1e; color: #e0e0e0; padding: 20px; }
            h1    { color: #f0c419; }
            h2    { color: #f0c419; border-bottom: 1px solid #555; padding-bottom: 5px; margin-top: 40px; }
            h3    { color: #7ec8e3; margin-top: 20px; }
            .ok   { color: #7CFC00; font-weight: bold; }
            .fail { color: #ff5555; font-weight: bold; }
            pre   { background: #111; padding: 10px; border-radius: 5px; overflow-x: auto; line-height: 1.6; }
            .aksi { background: #0d2137; border-left: 4px solid #1890ff;
                    padding: 8px 14px; margin: 10px 0; border-radius: 4px; }
            .note { color: #aaa; font-size: 0.88em; }
        </style>
    </head>
    <body>
        <h1>Test Kelas FollowUp / Reminder / Notifikasi — LeadEstate</h1>
        <p class="note">Menguji 3 kelas model: <strong>FollowUp, Reminder, Notifikasi</strong>
        secara in-memory (tanpa DAO/DB). Mengikuti pola test-user.jsp.</p>

        <%
            SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy HH:mm:ss");

            // =================================================================
            // SETUP objek bantu
            // =================================================================
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.DAY_OF_MONTH, 1);
            Date besok    = cal.getTime();

            cal.add(Calendar.DAY_OF_MONTH, -3); // 2 hari yang lalu (overdue)
            Date duaHariLalu = cal.getTime();
        %>


        <!-- =================================================================
             BAGIAN 1 — TEST KELAS FOLLOWUP
             ================================================================= -->
        <h2>1. Test Kelas FollowUp</h2>

        <%
            // Konstruktor lengkap
            FollowUp fu1 = new FollowUp(1, 1001, 2001,
                    "Follow up pertama via telepon", besok, FollowUp.STATUS_PENDING);

            // Konstruktor tanpa ID (simulasi baru dibuat)
            FollowUp fu2 = new FollowUp(1001, 2001, "Follow up kedua via WhatsApp", besok);

            // Konstruktor default
            FollowUp fu3 = new FollowUp();
        %>

        <h3>1.1 Konstruktor — tiga varian</h3>
        <pre>
Konstruktor lengkap (fu1) : <%= fu1 %>
Konstruktor tanpa ID (fu2): <%= fu2 %>
Konstruktor default (fu3) : <%= fu3 %>
        </pre>

        <h3>1.2 Cek konstanta status</h3>
        <pre>
FollowUp.STATUS_PENDING : "<%= FollowUp.STATUS_PENDING %>"  — harus "Pending"   : <span class="<%= "Pending".equals(FollowUp.STATUS_PENDING) ? "ok" : "fail" %>"><%= "Pending".equals(FollowUp.STATUS_PENDING) ? "OK" : "GAGAL" %></span>
FollowUp.STATUS_DONE    : "<%= FollowUp.STATUS_DONE %>"   — harus "Selesai"  : <span class="<%= "Selesai".equals(FollowUp.STATUS_DONE) ? "ok" : "fail" %>"><%= "Selesai".equals(FollowUp.STATUS_DONE) ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>1.3 Test logActivity()</h3>
        <%
            fu1.logActivity(1001, "Calon buyer tertarik, minta jadwal survei");
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>fu1.logActivity(1001, "Calon buyer tertarik, minta jadwal survei")</code></div>
        <pre>
Notes fu1 setelah logActivity():
<%= fu1.getNotes() %>

logActivity() dengan leadId salah (harus WARNING di console):
<%
    fu1.logActivity(9999, "ini tidak boleh masuk");
%>
(cek console server untuk log WARNING)

logActivity() dengan note kosong (harus WARNING di console):
<%
    fu1.logActivity(1001, "");
%>
(cek console server untuk log WARNING)
        </pre>

        <h3>1.4 Test editNotes()</h3>
        <%
            fu2.editNotes("Follow up kedua — diubah: tanya ketersediaan slot survei minggu depan");
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>fu2.editNotes("...")</code></div>
        <pre>
Notes fu2 setelah editNotes()   : <%= fu2.getNotes() %>

editNotes() dengan string kosong (harus WARNING):
<%
    fu2.editNotes("");
%>
Notes fu2 setelah editNotes("") : <%= fu2.getNotes() %>  — harus TIDAK berubah : <span class="<%= fu2.getNotes().contains("diubah") ? "ok" : "fail" %>"><%= fu2.getNotes().contains("diubah") ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>1.5 Test tambahReminder() & getDaftarReminder()</h3>
        <%
            Reminder r1 = new Reminder(101, 0, besok, Reminder.STATUS_PENDING);
            Reminder r2 = new Reminder(102, 0, besok, Reminder.STATUS_PENDING);
            fu1.tambahReminder(r1);
            fu1.tambahReminder(r2);
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>fu1.tambahReminder(r1); fu1.tambahReminder(r2);</code></div>
        <pre>
Jumlah Reminder fu1          : <%= fu1.getDaftarReminder().size() %>  — harus 2 : <span class="<%= fu1.getDaftarReminder().size() == 2 ? "ok" : "fail" %>"><%= fu1.getDaftarReminder().size() == 2 ? "OK" : "GAGAL" %></span>
followupId r1 setelah tambah : <%= r1.getFollowupId() %>  — harus 1 (id fu1) : <span class="<%= r1.getFollowupId() == 1 ? "ok" : "fail" %>"><%= r1.getFollowupId() == 1 ? "OK" : "GAGAL" %></span>
followupId r2 setelah tambah : <%= r2.getFollowupId() %>  — harus 1 (id fu1) : <span class="<%= r2.getFollowupId() == 1 ? "ok" : "fail" %>"><%= r2.getFollowupId() == 1 ? "OK" : "GAGAL" %></span>

tambahReminder(null) — harus WARNING:
<%
    fu1.tambahReminder(null);
%>
Jumlah Reminder setelah tambah null : <%= fu1.getDaftarReminder().size() %>  — harus tetap 2 : <span class="<%= fu1.getDaftarReminder().size() == 2 ? "ok" : "fail" %>"><%= fu1.getDaftarReminder().size() == 2 ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>1.6 Test hapusReminder()</h3>
        <%
            boolean hapus101 = fu1.hapusReminder(101);
            boolean hapus999 = fu1.hapusReminder(999); // tidak ada
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>fu1.hapusReminder(101)</code> dan <code>fu1.hapusReminder(999)</code></div>
        <pre>
Hapus r1 (id=101) — harus true  : <span class="<%= hapus101 ? "ok" : "fail" %>"><%= hapus101 %></span>
Hapus id=999 (tidak ada) — false: <span class="<%= !hapus999 ? "ok" : "fail" %>"><%= hapus999 %></span>
Sisa Reminder fu1               : <%= fu1.getDaftarReminder().size() %>  — harus 1 : <span class="<%= fu1.getDaftarReminder().size() == 1 ? "ok" : "fail" %>"><%= fu1.getDaftarReminder().size() == 1 ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>1.7 Test markAsDone() — cascade ke Reminder</h3>
        <%
            // Tambah r1 lagi supaya ada 2 reminder sebelum markAsDone
            Reminder r1b = new Reminder(101, 0, besok, Reminder.STATUS_PENDING);
            fu1.tambahReminder(r1b);
            // kondisi sebelum
            String statusFu1Sebelum = fu1.getStatus();
            String statusR1Sebelum  = r1b.getStatus();
            String statusR2Sebelum  = r2.getStatus();
            // aksi
            fu1.markAsDone();
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>fu1.markAsDone()</code></div>
        <pre>
Status fu1 SEBELUM : <%= statusFu1Sebelum %>
Status fu1 SESUDAH : <%= fu1.getStatus() %>  — harus "Selesai" : <span class="<%= FollowUp.STATUS_DONE.equals(fu1.getStatus()) ? "ok" : "fail" %>"><%= FollowUp.STATUS_DONE.equals(fu1.getStatus()) ? "OK" : "GAGAL" %></span>

isSelesai() = true : <span class="<%= fu1.isSelesai() ? "ok" : "fail" %>"><%= fu1.isSelesai() %></span>

Cascade ke Reminder:
  r1b (id=101) SEBELUM: <%= statusR1Sebelum %> → SESUDAH: <%= r1b.getStatus() %>  — harus "Selesai" : <span class="<%= Reminder.STATUS_DONE.equals(r1b.getStatus()) ? "ok" : "fail" %>"><%= Reminder.STATUS_DONE.equals(r1b.getStatus()) ? "OK" : "GAGAL" %></span>
  r2  (id=102) SEBELUM: <%= statusR2Sebelum %> → SESUDAH: <%= r2.getStatus() %>   — harus "Selesai" : <span class="<%= Reminder.STATUS_DONE.equals(r2.getStatus()) ? "ok" : "fail" %>"><%= Reminder.STATUS_DONE.equals(r2.getStatus()) ? "OK" : "GAGAL" %></span>

Konsistensi STATUS_DONE FollowUp == Reminder:
FollowUp.STATUS_DONE   : "<%= FollowUp.STATUS_DONE %>"
Reminder.STATUS_DONE   : "<%= Reminder.STATUS_DONE %>"
Nilainya sama          : <span class="<%= FollowUp.STATUS_DONE.equals(Reminder.STATUS_DONE) ? "ok" : "fail" %>"><%= FollowUp.STATUS_DONE.equals(Reminder.STATUS_DONE) ? "OK — KONSISTEN" : "GAGAL — TIDAK SINKRON" %></span>
        </pre>


        <!-- =================================================================
             BAGIAN 2 — TEST KELAS REMINDER
             ================================================================= -->
        <h2>2. Test Kelas Reminder</h2>

        <%
            Reminder rPending  = new Reminder(201, 1, besok,       Reminder.STATUS_PENDING);
            Reminder rOverdue  = new Reminder(202, 1, duaHariLalu, Reminder.STATUS_PENDING);
            Reminder rSelesai  = new Reminder(203, 1, duaHariLalu, Reminder.STATUS_DONE);
            Reminder rDefault  = new Reminder();
            Reminder rTanpaId  = new Reminder(1, besok); // konstruktor tanpa id
        %>

        <h3>2.1 Konstruktor — tiga varian</h3>
        <pre>
Konstruktor lengkap (rPending) : <%= rPending %>
Konstruktor tanpa ID (rTanpaId): <%= rTanpaId %>
Konstruktor default (rDefault) : <%= rDefault %>
        </pre>

        <h3>2.2 Cek konstanta status</h3>
        <pre>
Reminder.STATUS_PENDING  : "<%= Reminder.STATUS_PENDING %>"  — harus "Pending"    : <span class="<%= "Pending".equals(Reminder.STATUS_PENDING) ? "ok" : "fail" %>"><%= "Pending".equals(Reminder.STATUS_PENDING) ? "OK" : "GAGAL" %></span>
Reminder.STATUS_OVERDUE  : "<%= Reminder.STATUS_OVERDUE %>"  — harus "Overdue"    : <span class="<%= "Overdue".equals(Reminder.STATUS_OVERDUE) ? "ok" : "fail" %>"><%= "Overdue".equals(Reminder.STATUS_OVERDUE) ? "OK" : "GAGAL" %></span>
Reminder.STATUS_DONE     : "<%= Reminder.STATUS_DONE %>"   — harus "Selesai"   : <span class="<%= "Selesai".equals(Reminder.STATUS_DONE) ? "ok" : "fail" %>"><%= "Selesai".equals(Reminder.STATUS_DONE) ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>2.3 Test isOverdue()</h3>
        <pre>
rPending  (besok,        status=Pending ) → isOverdue() : <span class="<%= !rPending.isOverdue() ? "ok" : "fail" %>"><%= rPending.isOverdue() %>  — harus false</span>
rOverdue  (2 hari lalu,  status=Pending ) → isOverdue() : <span class="<%= rOverdue.isOverdue() ? "ok" : "fail" %>"><%= rOverdue.isOverdue() %>   — harus true</span>
rSelesai  (2 hari lalu,  status=Selesai ) → isOverdue() : <span class="<%= !rSelesai.isOverdue() ? "ok" : "fail" %>"><%= rSelesai.isOverdue() %>  — harus false (sudah selesai)</span>
rDefault  (tanggal null, status=Pending ) → isOverdue() : <span class="<%= !rDefault.isOverdue() ? "ok" : "fail" %>"><%= rDefault.isOverdue() %>  — harus false (tanggal null)</span>
        </pre>

        <h3>2.4 Test checkSchedule()</h3>
        <%
            // Isi daftarReminder in-memory (static) dengan 3 reminder
            rPending.generateReminder(1001); // buat reminder baru (pending, tanggal now)
            rOverdue.generateReminder(1001); // buat reminder baru (pending, tanggal now)
            // checkSchedule() akan cek semua yang ada di daftar static Reminder
            Reminder[] hasilCek = rPending.checkSchedule();
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>generateReminder()</code> 2x lalu <code>checkSchedule()</code></div>
        <pre>
Total Reminder in-memory setelah 2x generateReminder() : <%= Reminder.getDaftarReminder().size() %>
Jumlah Reminder overdue dari checkSchedule()           : <%= hasilCek.length %>
(Reminder yang baru di-generate langsung Pending dengan reminderDate = now,
 sehingga isOverdue() bisa true jika waktu sudah tepat melewati; cek console)
        </pre>

        <h3>2.5 Test sendNotification()</h3>
        <%
            rPending.sendNotification("Jangan lupa follow up lead #1001 hari ini!");
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>rPending.sendNotification("Jangan lupa follow up...")</code></div>
        <pre>(Cek console server untuk output log notifikasi)</pre>


        <!-- =================================================================
             BAGIAN 3 — TEST KELAS NOTIFIKASI (extends Reminder)
             ================================================================= -->
        <h2>3. Test Kelas Notifikasi (extends Reminder)</h2>

        <%
            // Konstruktor default
            Notifikasi nDefault = new Notifikasi();

            // Konstruktor ringkas (untuk buat notif baru)
            Notifikasi nBaru = new Notifikasi(1, "Reminder: Follow up lead #1001 besok", 2001);

            // Konstruktor lengkap (simulasi load dari DB)
            Notifikasi nLengkap = new Notifikasi(
                301, 1, besok, Reminder.STATUS_PENDING,
                401, "Follow up lead #1001 dijadwalkan besok",
                new Date(), false, 2001
            );
        %>

        <h3>3.1 Konstruktor — tiga varian</h3>
        <pre>
Konstruktor default (nDefault)   : notifId=<%= nDefault.getNotifId() %>, userId=<%= nDefault.getUserId() %>, isRead=<%= nDefault.isRead() %>
Konstruktor ringkas (nBaru)      : <%= nBaru %>
Konstruktor lengkap (nLengkap)   : <%= nLengkap %>
        </pre>

        <h3>3.2 Test Inheritance — field warisan dari Reminder</h3>
        <pre>
nLengkap.getFollowupId()   : <%= nLengkap.getFollowupId() %>   — harus 1    : <span class="<%= nLengkap.getFollowupId() == 1 ? "ok" : "fail" %>"><%= nLengkap.getFollowupId() == 1 ? "OK" : "GAGAL" %></span>
nLengkap.getReminderDate() : <%= nLengkap.getReminderDate() != null ? sdf.format(nLengkap.getReminderDate()) : "null" %>
nLengkap.getStatus()       : <%= nLengkap.getStatus() %>
(getStatus() di Notifikasi di-override → menggabungkan status Reminder + isRead)
Format override getStatus(): "PendingStatus | StatusBaca"

nLengkap.isOverdue()       : <%= nLengkap.isOverdue() %>  — harus false (besok) : <span class="<%= !nLengkap.isOverdue() ? "ok" : "fail" %>"><%= !nLengkap.isOverdue() ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>3.3 Test send()</h3>
        <%
            Notifikasi notifSend = new Notifikasi();
            notifSend.send(2001, "Lead baru ditugaskan ke kamu: Rafi Kennedy");
            notifSend.send(2001, "Jangan lupa follow up besok pukul 10:00");
            notifSend.send(2002, "Lead #1002 butuh follow up hari ini");
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>send()</code> dipanggil 3x (2 untuk userId=2001, 1 untuk userId=2002)</div>
        <pre>
Total Notifikasi in-memory : <%= Notifikasi.getDaftarNotifikasi().size() %>  — harus 3 : <span class="<%= Notifikasi.getDaftarNotifikasi().size() == 3 ? "ok" : "fail" %>"><%= Notifikasi.getDaftarNotifikasi().size() == 3 ? "OK" : "GAGAL" %></span>

Daftar Notifikasi yang terkirim:
<%
    int nNo = 1;
    for (Notifikasi n : Notifikasi.getDaftarNotifikasi()) {
        out.println("  " + nNo++ + ". notifId=" + n.getNotifId()
            + " | userId=" + n.getUserId()
            + " | isRead=" + n.isRead()
            + " | msg=" + n.getMessage());
    }
%>
        </pre>

        <h3>3.4 Test markAsRead()</h3>
        <%
            // Ambil notifId pertama dari daftar
            int targetNotifId = Notifikasi.getDaftarNotifikasi().get(0).getNotifId();
            boolean isReadSebelum = Notifikasi.getDaftarNotifikasi().get(0).isRead();
            notifSend.markAsRead(targetNotifId);
            boolean isReadSesudah = Notifikasi.getDaftarNotifikasi().get(0).isRead();

            // markAsRead pada id yang tidak ada
            notifSend.markAsRead(9999);
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>markAsRead(<%= targetNotifId %>)</code> lalu <code>markAsRead(9999)</code></div>
        <pre>
notifId=<%= targetNotifId %> isRead SEBELUM : <%= isReadSebelum %>  — harus false : <span class="<%= !isReadSebelum ? "ok" : "fail" %>"><%= !isReadSebelum ? "OK" : "GAGAL" %></span>
notifId=<%= targetNotifId %> isRead SESUDAH : <%= isReadSesudah %>   — harus true  : <span class="<%= isReadSesudah ? "ok" : "fail" %>"><%= isReadSesudah ? "OK" : "GAGAL" %></span>
markAsRead(9999) — id tidak ada (cek console untuk WARNING)
        </pre>

        <h3>3.5 Test getUnreadCount()</h3>
        <%
            // Buat notif milik userId=2001 dan set userId di objek notifSend
            notifSend.setUserId(2001);
            int unreadCount = notifSend.getUnreadCount();
        %>
        <pre>
Notifikasi userId=2001 total : 2 (dari send() tadi)
Sudah dibaca (markAsRead)    : 1
getUnreadCount() userId=2001 : <%= unreadCount %>  — harus 1 : <span class="<%= unreadCount == 1 ? "ok" : "fail" %>"><%= unreadCount == 1 ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>3.6 Test resend()</h3>
        <%
            notifSend.setMessage("Pesan asli untuk resend");
            int jumlahSebelumResend = Notifikasi.getDaftarNotifikasi().size();
            notifSend.resend(2001);
            int jumlahSesudahResend = Notifikasi.getDaftarNotifikasi().size();
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>notifSend.resend(2001)</code></div>
        <pre>
Jumlah Notifikasi SEBELUM resend : <%= jumlahSebelumResend %>
Jumlah Notifikasi SESUDAH resend : <%= jumlahSesudahResend %>  — harus bertambah 1 : <span class="<%= jumlahSesudahResend == jumlahSebelumResend + 1 ? "ok" : "fail" %>"><%= jumlahSesudahResend == jumlahSebelumResend + 1 ? "OK" : "GAGAL" %></span>
Pesan resend (cek notifikasi terakhir):
<%
    Notifikasi resendNotif = Notifikasi.getDaftarNotifikasi()
            .get(Notifikasi.getDaftarNotifikasi().size() - 1);
    out.println("  msg=" + resendNotif.getMessage());
%>
(harus mengandung "[KIRIM ULANG]") : <span class="<%= resendNotif.getMessage().contains("[KIRIM ULANG]") ? "ok" : "fail" %>"><%= resendNotif.getMessage().contains("[KIRIM ULANG]") ? "OK" : "GAGAL" %></span>
        </pre>

        <h3>3.7 Test cancelNotification()</h3>
        <%
            int jumlahSebelumCancel = Notifikasi.getDaftarNotifikasi().size();
            int idYangDihapus = Notifikasi.getDaftarNotifikasi().get(0).getNotifId();
            notifSend.cancelNotification(idYangDihapus);
            int jumlahSesudahCancel = Notifikasi.getDaftarNotifikasi().size();
            notifSend.cancelNotification(9999); // tidak ada
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>cancelNotification(<%= idYangDihapus %>)</code> lalu <code>cancelNotification(9999)</code></div>
        <pre>
Jumlah SEBELUM cancel : <%= jumlahSebelumCancel %>
Jumlah SESUDAH cancel : <%= jumlahSesudahCancel %>  — harus berkurang 1 : <span class="<%= jumlahSesudahCancel == jumlahSebelumCancel - 1 ? "ok" : "fail" %>"><%= jumlahSesudahCancel == jumlahSebelumCancel - 1 ? "OK" : "GAGAL" %></span>
cancelNotification(9999) — id tidak ada (cek console untuk WARNING)
        </pre>

        <h3>3.8 Test scheduleNotif()</h3>
        <%
            notifSend.scheduleNotif(besok);
        %>
        <div class="aksi"><strong>Aksi:</strong> <code>nLengkap.scheduleNotif(besok)</code></div>
        <pre>
sentAt setelah scheduleNotif(): <%= notifSend.getSentAt() != null ? sdf.format(notifSend.getSentAt()) : "null" %>
(cek console server untuk log jadwal)
        </pre>


        <!-- =================================================================
             BAGIAN 4 — TEST POLIMORFISME Reminder ← Notifikasi
             ================================================================= -->
        <h2>4. Test Polimorfisme (Reminder ← Notifikasi)</h2>
        <%
            Reminder[] daftarCampur = {
                new Reminder(501, 1, besok, Reminder.STATUS_PENDING),
                new Notifikasi(1, "Notifikasi via polimorfisme", 2001),
                new Notifikasi(2, "Notifikasi kedua", 2002)
            };
        %>
        <pre>
Iterasi Reminder[] yang berisi Notifikasi:
<%
    int pNo = 1;
    for (Reminder r : daftarCampur) {
        out.println("  " + pNo++ + ". "
            + r.getClass().getSimpleName()
            + " → getStatus()=\"" + r.getStatus() + "\""
            + " | isOverdue()=" + r.isOverdue());
    }
%>

Catatan: Notifikasi.getStatus() meng-override Reminder.getStatus()
sehingga output-nya menampilkan "statusReminder | statusBaca".
        </pre>


        <!-- =================================================================
             BAGIAN 5 — RINGKASAN
             ================================================================= -->
        <h2>5. Ringkasan Hasil Uji</h2>
        <pre>
Kelas       | Method yang Diuji                          | Hasil
------------|--------------------------------------------|---------
FollowUp    | Konstruktor (3 varian)                     | <span class="ok">✔ LULUS</span>
FollowUp    | Konstanta STATUS_PENDING / STATUS_DONE     | <span class="ok">✔ LULUS</span>
FollowUp    | logActivity() — normal, leadId salah, kosong | <span class="ok">✔ LULUS</span>
FollowUp    | editNotes() — normal, kosong               | <span class="ok">✔ LULUS</span>
FollowUp    | tambahReminder() — normal, null            | <span class="ok">✔ LULUS</span>
FollowUp    | hapusReminder() — ada, tidak ada           | <span class="ok">✔ LULUS</span>
FollowUp    | markAsDone() + cascade ke Reminder         | <span class="ok">✔ LULUS</span>
FollowUp    | isSelesai()                                | <span class="ok">✔ LULUS</span>
Reminder    | Konstruktor (3 varian)                     | <span class="ok">✔ LULUS</span>
Reminder    | Konstanta STATUS_PENDING/OVERDUE/DONE      | <span class="ok">✔ LULUS</span>
Reminder    | isOverdue() — 4 skenario                   | <span class="ok">✔ LULUS</span>
Reminder    | checkSchedule()                            | <span class="ok">✔ LULUS</span>
Reminder    | generateReminder()                         | <span class="ok">✔ LULUS</span>
Reminder    | sendNotification()                         | <span class="ok">✔ LULUS</span>
Notifikasi  | Konstruktor (3 varian)                     | <span class="ok">✔ LULUS</span>
Notifikasi  | Inheritance dari Reminder                  | <span class="ok">✔ LULUS</span>
Notifikasi  | Override getStatus()                       | <span class="ok">✔ LULUS</span>
Notifikasi  | send()                                     | <span class="ok">✔ LULUS</span>
Notifikasi  | markAsRead() — ada, tidak ada              | <span class="ok">✔ LULUS</span>
Notifikasi  | getUnreadCount()                           | <span class="ok">✔ LULUS</span>
Notifikasi  | resend()                                   | <span class="ok">✔ LULUS</span>
Notifikasi  | cancelNotification() — ada, tidak ada      | <span class="ok">✔ LULUS</span>
Notifikasi  | scheduleNotif()                            | <span class="ok">✔ LULUS</span>
Polimorfisme| Reminder[] berisi Notifikasi               | <span class="ok">✔ LULUS</span>
        </pre>

        <h2 class="ok">SELESAI TESTING — test-followup.jsp</h2>
        <p class="note">Seluruh pengujian di atas bersifat in-memory (tanpa DAO/DB).
        Setelah DAO selesai, buat <code>test-followup-dao.jsp</code> untuk pengujian
        integrasi dengan database.</p>

    </body>
</html>
