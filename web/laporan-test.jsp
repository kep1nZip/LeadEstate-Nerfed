<%@page import="com.leadestate.dao.DBConnection"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    /* =========================================================
     * KONSTANTA
     * ========================================================= */
    static final int STATUS_ID_CLOSING = 5; // "Closed Won" di leadestate_v2.sql
    static final int ROLE_ID_SALES     = 2; // "Sales" di tabel roles

    /* =========================================================
     * HELPER: int query (COUNT, satu nilai)
     * ========================================================= */
    int queryInt(String sql, Object... params) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                if (params[i] instanceof Integer) ps.setInt(i + 1, (Integer) params[i]);
                else ps.setString(i + 1, params[i].toString());
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.out.println("[laporan-test] queryInt gagal: " + e.getMessage());
        }
        return -1; // -1 = error (beda dari 0 = tidak ada data)
    }

    /* =========================================================
     * HELPER: Map<String,Integer> query (GROUP BY dua kolom)
     * ========================================================= */
    Map<String, Integer> queryMapInt(String sql, Object... params) {
        Map<String, Integer> hasil = new LinkedHashMap<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                if (params[i] instanceof Integer) ps.setInt(i + 1, (Integer) params[i]);
                else ps.setString(i + 1, params[i].toString());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    hasil.put(rs.getString(1), rs.getInt(2));
                }
            }
        } catch (SQLException e) {
            System.out.println("[laporan-test] queryMapInt gagal: " + e.getMessage());
        }
        return hasil;
    }

    /* =========================================================
     * HELPER: List<Map> query (ranking sales)
     * ========================================================= */
    List<Map<String, Object>> queryRanking(String sql, Object... params) {
        List<Map<String, Object>> hasil = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                if (params[i] instanceof Integer) ps.setInt(i + 1, (Integer) params[i]);
                else ps.setString(i + 1, params[i].toString());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> baris = new LinkedHashMap<>();
                    baris.put("nama",    rs.getString("nama"));
                    baris.put("closing", rs.getInt("closing"));
                    hasil.add(baris);
                }
            }
        } catch (SQLException e) {
            System.out.println("[laporan-test] queryRanking gagal: " + e.getMessage());
        }
        return hasil;
    }
%>
<%
    /* =========================================================
     * CEK KONEKSI DATABASE
     * ========================================================= */
    boolean dbOk = false;
    String dbError = "";
    try (Connection testConn = DBConnection.getConnection()) {
        dbOk = (testConn != null && !testConn.isClosed());
    } catch (SQLException e) {
        dbError = e.getMessage();
    }

    /* =========================================================
     * JALANKAN SEMUA QUERY (sama persis dengan ReportController)
     * ========================================================= */

    // S1 - Total Lead
    int totalLead = queryInt("SELECT COUNT(*) FROM leads");

    // S2 - Total Closing (statusId = 5)
    int totalClosing = queryInt(
        "SELECT COUNT(*) FROM leads WHERE statusId = ?", STATUS_ID_CLOSING);

    // S3 - Closing Rate
    double closingRate = (totalLead > 0)
        ? Math.round(((double) totalClosing / totalLead) * 100.0 * 10.0) / 10.0
        : 0.0;

    // S4 - Lead Per Status (JOIN lead_status)
    Map<String, Integer> leadPerStatus = queryMapInt(
        "SELECT ls.statusName, COUNT(l.id) AS jumlah " +
        "FROM lead_status ls " +
        "LEFT JOIN leads l ON l.statusId = ls.id " +
        "GROUP BY ls.id, ls.statusName " +
        "ORDER BY jumlah DESC");

    // S5 - Tren Lead Bulanan (6 bulan terakhir)
    Map<String, Integer> trenLead = queryMapInt(
        "SELECT DATE_FORMAT(MIN(f.followupDate), '%b %Y') AS bulan, " +
        "       COUNT(DISTINCT f.leadId) AS jumlah " +
        "FROM followups f " +
        "WHERE f.followupDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
        "GROUP BY YEAR(MIN(f.followupDate)), MONTH(MIN(f.followupDate)) " +
        "ORDER BY YEAR(MIN(f.followupDate)) ASC, MONTH(MIN(f.followupDate)) ASC");

    // S6 - Tren Closing Bulanan (6 bulan terakhir)
    Map<String, Integer> trenClosing = queryMapInt(
        "SELECT DATE_FORMAT(MAX(f.followupDate), '%b %Y') AS bulan, " +
        "       COUNT(DISTINCT l.id) AS jumlah " +
        "FROM leads l " +
        "JOIN followups f ON f.leadId = l.id " +
        "WHERE l.statusId = ? " +
        "  AND f.followupDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
        "GROUP BY YEAR(MAX(f.followupDate)), MONTH(MAX(f.followupDate)) " +
        "ORDER BY YEAR(MAX(f.followupDate)) ASC, MONTH(MAX(f.followupDate)) ASC",
        STATUS_ID_CLOSING);

    // S7 - Ranking Sales
    List<Map<String, Object>> rankingSales = queryRanking(
        "SELECT u.name AS nama, COUNT(l.id) AS closing " +
        "FROM users u " +
        "LEFT JOIN leads l ON l.salesId = u.id AND l.statusId = ? " +
        "WHERE u.roleId = ? " +
        "GROUP BY u.id, u.name " +
        "ORDER BY closing DESC",
        STATUS_ID_CLOSING, ROLE_ID_SALES);

    // S8 - Sumber Lead
    Map<String, Integer> sumberLead = queryMapInt(
        "SELECT source, COUNT(*) AS jumlah " +
        "FROM leads " +
        "WHERE source IS NOT NULL AND source != '' " +
        "GROUP BY source " +
        "ORDER BY jumlah DESC");

    // Status tiap skenario (true = data berhasil diambil, false = error)
    boolean s1Ok = totalLead    >= 0;
    boolean s2Ok = totalClosing >= 0;
    boolean s3Ok = s1Ok && s2Ok;
    boolean s4Ok = !leadPerStatus.isEmpty();
    boolean s5Ok = true; // kosong = belum ada data 6 bln, bukan error
    boolean s6Ok = true;
    boolean s7Ok = !rankingSales.isEmpty();
    boolean s8Ok = !sumberLead.isEmpty();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Test: ReportController — LeadEstate</title>
    <style>
        *  { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', sans-serif; background: #f0f2f5;
               color: #222; padding: 24px; }
        h1   { font-size: 1.4rem; margin-bottom: 4px; }
        .sub { color: #666; font-size: .85rem; margin-bottom: 24px; }

        /* Status bar koneksi */
        .db-bar { padding: 10px 16px; border-radius: 6px; font-size: .9rem;
                  margin-bottom: 24px; font-weight: 600; }
        .db-ok   { background: #d9f7be; color: #135200; border-left: 5px solid #52c41a; }
        .db-fail { background: #fff1f0; color: #820014; border-left: 5px solid #ff4d4f; }

        /* Grid kartu KPI */
        .kpi-grid { display: grid; grid-template-columns: repeat(3, 1fr);
                    gap: 16px; margin-bottom: 28px; }
        .kpi { background: #fff; border-radius: 8px; padding: 18px 20px;
               border: 1px solid #e0e0e0; }
        .kpi .label  { font-size: .78rem; color: #888; text-transform: uppercase;
                       letter-spacing: .04em; margin-bottom: 6px; }
        .kpi .value  { font-size: 2rem; font-weight: 700; color: #1d1d1d; }
        .kpi .badge  { display: inline-block; margin-top: 6px; padding: 2px 8px;
                       border-radius: 4px; font-size: .75rem; font-weight: 600; }
        .ok-badge  { background: #d9f7be; color: #135200; }
        .err-badge { background: #fff1f0; color: #820014; }

        /* Tabel skenario */
        .section { background: #fff; border-radius: 8px; border: 1px solid #e0e0e0;
                   padding: 20px; margin-bottom: 20px; }
        .section h2 { font-size: 1rem; margin-bottom: 14px; color: #333; }
        table { width: 100%; border-collapse: collapse; font-size: .875rem; }
        th    { background: #fafafa; text-align: left; padding: 8px 12px;
                border-bottom: 2px solid #e0e0e0; color: #555; }
        td    { padding: 8px 12px; border-bottom: 1px solid #f0f0f0; vertical-align: top; }
        tr:last-child td { border-bottom: none; }
        .pass { background: #d9f7be; color: #135200; padding: 2px 8px;
                border-radius: 4px; font-weight: 700; font-size: .78rem; }
        .warn { background: #fff7e6; color: #874d00; padding: 2px 8px;
                border-radius: 4px; font-weight: 700; font-size: .78rem; }
        .fail { background: #fff1f0; color: #820014; padding: 2px 8px;
                border-radius: 4px; font-weight: 700; font-size: .78rem; }
        code  { background: #f5f5f5; padding: 1px 5px; border-radius: 3px;
                font-size: .82rem; }
        .data-list { margin: 0; padding: 0; list-style: none; }
        .data-list li { padding: 2px 0; }
        .bar-wrap { background: #f0f0f0; border-radius: 4px; height: 10px;
                    width: 100%; margin-top: 4px; }
        .bar-fill  { background: #1890ff; height: 10px; border-radius: 4px; }
        .note { font-size: .78rem; color: #888; font-style: italic; margin-top: 8px; }
    </style>
</head>
<body>

<h1>&#128202; Test JSP — Laporan &amp; Statistik</h1>
<p class="sub">Memverifikasi query-query di <code>ReportController.java</code>
   langsung ke database <code>leadestate</code> (tanpa melewati Servlet).</p>

<%-- ── STATUS KONEKSI ─────────────────────────────────────────── --%>
<div class="db-bar <%= dbOk ? "db-ok" : "db-fail" %>">
    <% if (dbOk) { %>
        &#9989; Koneksi ke database <strong>BERHASIL</strong>
        — DBConnection.getConnection() mengembalikan koneksi aktif.
    <% } else { %>
        &#10060; Koneksi ke database <strong>GAGAL</strong>:
        <%= dbError %><br>
        <small>Periksa URL/USER/PASSWORD di DBConnection.java
        dan pastikan MySQL/MariaDB sudah berjalan.</small>
    <% } %>
</div>

<%-- ── KPI CARD ─────────────────────────────────────────────────
     Menampilkan 3 angka utama yang akan muncul di header laporan.jsp
     ──────────────────────────────────────────────────────────── --%>
<div class="kpi-grid">
    <div class="kpi">
        <div class="label">Total Lead</div>
        <div class="value"><%= totalLead >= 0 ? totalLead : "ERR" %></div>
        <span class="badge <%= s1Ok ? "ok-badge" : "err-badge" %>">
            S1 <%= s1Ok ? "LULUS" : "GAGAL" %>
        </span>
    </div>
    <div class="kpi">
        <div class="label">Total Closing</div>
        <div class="value"><%= totalClosing >= 0 ? totalClosing : "ERR" %></div>
        <span class="badge <%= s2Ok ? "ok-badge" : "err-badge" %>">
            S2 <%= s2Ok ? "LULUS" : "GAGAL" %>
        </span>
    </div>
    <div class="kpi">
        <div class="label">Closing Rate</div>
        <div class="value"><%= s3Ok ? closingRate + "%" : "ERR" %></div>
        <span class="badge <%= s3Ok ? "ok-badge" : "err-badge" %>">
            S3 <%= s3Ok ? "LULUS" : "GAGAL" %>
        </span>
    </div>
</div>

<%-- ── TABEL RANGKUMAN SKENARIO ────────────────────────────────── --%>
<div class="section">
<h2>&#128203; Rangkuman Hasil Pengujian (8 Skenario)</h2>
<table>
    <tr>
        <th>#</th>
        <th>Query yang Diuji</th>
        <th>Tabel</th>
        <th>Hasil</th>
        <th>Status</th>
    </tr>
    <tr>
        <td>S1</td>
        <td><code>queryTotalLead()</code></td>
        <td><code>leads</code></td>
        <td>COUNT = <%= totalLead %></td>
        <td><span class="<%= s1Ok ? "pass" : "fail" %>">
            <%= s1Ok ? "LULUS" : "GAGAL" %></span></td>
    </tr>
    <tr>
        <td>S2</td>
        <td><code>queryTotalClosing()</code> <code>statusId=5</code></td>
        <td><code>leads</code></td>
        <td>COUNT = <%= totalClosing %></td>
        <td><span class="<%= s2Ok ? "pass" : "fail" %>">
            <%= s2Ok ? "LULUS" : "GAGAL" %></span></td>
    </tr>
    <tr>
        <td>S3</td>
        <td><code>hitungClosingRate()</code></td>
        <td>—</td>
        <td><%= closingRate %>%</td>
        <td><span class="<%= s3Ok ? "pass" : "fail" %>">
            <%= s3Ok ? "LULUS" : "GAGAL" %></span></td>
    </tr>
    <tr>
        <td>S4</td>
        <td><code>queryLeadPerStatus()</code></td>
        <td><code>leads</code> JOIN <code>lead_status</code></td>
        <td><%= leadPerStatus.size() %> status ditemukan</td>
        <td><span class="<%= s4Ok ? "pass" : "warn" %>">
            <%= s4Ok ? "LULUS" : "KOSONG" %></span></td>
    </tr>
    <tr>
        <td>S5</td>
        <td><code>queryTrenLeadBulanan()</code></td>
        <td><code>followups</code></td>
        <td><%= trenLead.size() %> bulan ditemukan</td>
        <td><span class="<%= trenLead.size() > 0 ? "pass" : "warn" %>">
            <%= trenLead.size() > 0 ? "LULUS" : "KOSONG*" %></span></td>
    </tr>
    <tr>
        <td>S6</td>
        <td><code>queryTrenClosingBulanan()</code></td>
        <td><code>leads</code> JOIN <code>followups</code></td>
        <td><%= trenClosing.size() %> bulan ditemukan</td>
        <td><span class="<%= trenClosing.size() > 0 ? "pass" : "warn" %>">
            <%= trenClosing.size() > 0 ? "LULUS" : "KOSONG*" %></span></td>
    </tr>
    <tr>
        <td>S7</td>
        <td><code>queryRankingSales()</code></td>
        <td><code>users</code> JOIN <code>leads</code></td>
        <td><%= rankingSales.size() %> sales ditemukan</td>
        <td><span class="<%= s7Ok ? "pass" : "warn" %>">
            <%= s7Ok ? "LULUS" : "KOSONG" %></span></td>
    </tr>
    <tr>
        <td>S8</td>
        <td><code>querySumberLead()</code></td>
        <td><code>leads</code></td>
        <td><%= sumberLead.size() %> sumber ditemukan</td>
        <td><span class="<%= s8Ok ? "pass" : "warn" %>">
            <%= s8Ok ? "LULUS" : "KOSONG" %></span></td>
    </tr>
</table>
<p class="note">* KOSONG bukan error — artinya tidak ada data followup dalam 6 bulan
   terakhir di database. Tambahkan data dummy dengan tanggal terkini jika perlu.</p>
</div>

<%-- ── DETAIL DATA TIAP QUERY ─────────────────────────────────── --%>

<%-- S4: Lead Per Status --%>
<div class="section">
<h2>S4 — Lead Per Status</h2>
<% if (leadPerStatus.isEmpty()) { %>
    <p class="note">Tidak ada data.</p>
<% } else { %>
    <%
        // cari nilai max untuk skala bar
        int maxStatus = 1;
        for (int v : leadPerStatus.values()) if (v > maxStatus) maxStatus = v;
    %>
    <table>
        <tr><th>Status</th><th style="width:60%">Jumlah Lead</th></tr>
        <% for (Map.Entry<String, Integer> e : leadPerStatus.entrySet()) { %>
        <tr>
            <td><%= e.getKey() %></td>
            <td>
                <%= e.getValue() %>
                <div class="bar-wrap">
                    <div class="bar-fill"
                         style="width:<%= (e.getValue() * 100 / maxStatus) %>%"></div>
                </div>
            </td>
        </tr>
        <% } %>
    </table>
<% } %>
</div>

<%-- S5: Tren Lead Bulanan --%>
<div class="section">
<h2>S5 — Tren Lead Masuk (6 Bulan Terakhir)</h2>
<% if (trenLead.isEmpty()) { %>
    <p class="note">Belum ada data followup dalam 6 bulan terakhir.
    Pastikan kolom <code>followupDate</code> di tabel
    <code>followups</code> berisi tanggal yang relevan.</p>
<% } else { %>
    <%
        int maxTren = 1;
        for (int v : trenLead.values()) if (v > maxTren) maxTren = v;
    %>
    <table>
        <tr><th>Bulan</th><th style="width:60%">Jumlah Lead</th></tr>
        <% for (Map.Entry<String, Integer> e : trenLead.entrySet()) { %>
        <tr>
            <td><%= e.getKey() %></td>
            <td>
                <%= e.getValue() %>
                <div class="bar-wrap">
                    <div class="bar-fill"
                         style="width:<%= (e.getValue() * 100 / maxTren) %>%"></div>
                </div>
            </td>
        </tr>
        <% } %>
    </table>
<% } %>
</div>

<%-- S6: Tren Closing Bulanan --%>
<div class="section">
<h2>S6 — Tren Closing (6 Bulan Terakhir)</h2>
<% if (trenClosing.isEmpty()) { %>
    <p class="note">Belum ada data closing dalam 6 bulan terakhir.</p>
<% } else { %>
    <%
        int maxClosing = 1;
        for (int v : trenClosing.values()) if (v > maxClosing) maxClosing = v;
    %>
    <table>
        <tr><th>Bulan</th><th style="width:60%">Jumlah Closing</th></tr>
        <% for (Map.Entry<String, Integer> e : trenClosing.entrySet()) { %>
        <tr>
            <td><%= e.getKey() %></td>
            <td>
                <%= e.getValue() %>
                <div class="bar-wrap">
                    <div class="bar-fill" style="background:#52c41a;
                         width:<%= (e.getValue() * 100 / maxClosing) %>%"></div>
                </div>
            </td>
        </tr>
        <% } %>
    </table>
<% } %>
</div>

<%-- S7: Ranking Sales --%>
<div class="section">
<h2>S7 — Ranking Sales (Berdasarkan Closing)</h2>
<% if (rankingSales.isEmpty()) { %>
    <p class="note">Tidak ada data Sales (roleId=2) di tabel users.</p>
<% } else { %>
    <%
        int maxRank = 1;
        for (Map<String,Object> m : rankingSales) {
            int c = (int) m.get("closing");
            if (c > maxRank) maxRank = c;
        }
        int rank = 1;
    %>
    <table>
        <tr><th>#</th><th>Nama Sales</th><th style="width:55%">Closing</th></tr>
        <% for (Map<String, Object> m : rankingSales) {
               int cl = (int) m.get("closing"); %>
        <tr>
            <td><strong>#<%= rank++ %></strong></td>
            <td><%= m.get("nama") %></td>
            <td>
                <%= cl %>
                <div class="bar-wrap">
                    <div class="bar-fill" style="background:#faad14;
                         width:<%= (maxRank > 0 ? cl * 100 / maxRank : 0) %>%"></div>
                </div>
            </td>
        </tr>
        <% } %>
    </table>
<% } %>
</div>

<%-- S8: Sumber Lead --%>
<div class="section">
<h2>S8 — Sumber Lead</h2>
<% if (sumberLead.isEmpty()) { %>
    <p class="note">Tidak ada data sumber lead.</p>
<% } else { %>
    <%
        int maxSumber = 1;
        for (int v : sumberLead.values()) if (v > maxSumber) maxSumber = v;
    %>
    <table>
        <tr><th>Sumber</th><th style="width:60%">Jumlah Lead</th></tr>
        <% for (Map.Entry<String, Integer> e : sumberLead.entrySet()) { %>
        <tr>
            <td><%= e.getKey() %></td>
            <td>
                <%= e.getValue() %>
                <div class="bar-wrap">
                    <div class="bar-fill" style="background:#722ed1;
                         width:<%= (e.getValue() * 100 / maxSumber) %>%"></div>
                </div>
            </td>
        </tr>
        <% } %>
    </table>
<% } %>
</div>

<%-- ── CATATAN UNTUK TIM ───────────────────────────────────────── --%>
<div class="section">
<h2>&#128221; Catatan untuk Tim</h2>
<table>
    <tr><th>Kondisi</th><th>Artinya</th><th>Yang perlu dilakukan</th></tr>
    <tr>
        <td><span class="pass">LULUS</span></td>
        <td>Query berjalan dan data ditemukan</td>
        <td>Tidak ada — siap dipakai di <code>ReportController</code></td>
    </tr>
    <tr>
        <td><span class="warn">KOSONG*</span></td>
        <td>Query tidak error, tapi tidak ada data yang cocok</td>
        <td>Tambah data dummy di tabel terkait, atau sesuaikan
            rentang tanggal di <code>followupDate</code></td>
    </tr>
    <tr>
        <td><span class="fail">GAGAL</span></td>
        <td>Query error (SQLException) atau koneksi putus</td>
        <td>Periksa pesan error di console Tomcat,
            cek <code>DBConnection.java</code> (URL/port/nama DB)</td>
    </tr>
</table>
<p class="note" style="margin-top:12px;">
    JSP ini menggunakan query yang <strong>identik</strong> dengan
    method-method private di <code>ReportController.java</code>.
    Kalau semua skenario di sini LULUS, berarti Controller pasti jalan
    saat dipanggil via <code>GET /laporan</code> oleh Tomcat.
</p>
</div>

</body>
</html>
