<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>LeadEstate - Riwayat Follow Up</title>
    </head>
    <body>
        <h1>[PLACEHOLDER] Riwayat Follow Up - Lead #${leadId}</h1>
        <p>Mengacu pada panel kanan: <code>ReminderPage.jsx</code> / <code>ReminderPage.css</code></p>

        <c:if test="${not empty param.sukses}"><p style="color:green">Aksi '${param.sukses}' berhasil.</p></c:if>
        <c:if test="${not empty param.gagal}"><p style="color:red">Aksi '${param.gagal}' gagal.</p></c:if>

        <table border="1">
            <tr><th>ID</th><th>Notes</th><th>Tanggal</th><th>Status</th><th>Reminder</th><th>Aksi</th></tr>
            <c:forEach var="fu" items="${daftarFollowUp}">
                <tr>
                    <td>${fu.id}</td>
                    <td>${fu.notes}</td>
                    <td>${fu.followupDate}</td>
                    <td>${fu.status}</td>
                    <td>
                        <c:forEach var="r" items="${fu.daftarReminder}">
                            [#${r.id} - ${r.status}]<br/>
                        </c:forEach>
                    </td>
                    <td>
                        <form method="post" action="${pageContext.request.contextPath}/followup" style="display:inline">
                            <input type="hidden" name="action" value="selesai">
                            <input type="hidden" name="followupId" value="${fu.id}">
                            <button type="submit">Tandai Selesai</button>
                        </form>
                        <form method="post" action="${pageContext.request.contextPath}/followup" style="display:inline">
                            <input type="hidden" name="action" value="hapus">
                            <input type="hidden" name="followupId" value="${fu.id}">
                            <button type="submit">Hapus</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </table>

        <h2>Catat Aktivitas Baru</h2>
        <form method="post" action="${pageContext.request.contextPath}/followup">
            <input type="hidden" name="action" value="catat">
            <input type="hidden" name="leadId" value="${leadId}">
            <label>Sales Id</label><br>
            <input type="number" name="salesId" required><br>
            <label>Catatan</label><br>
            <textarea name="notes" required></textarea><br>
            <label>Tanggal Follow Up</label><br>
            <input type="datetime-local" name="followupDate" required><br>
            <button type="submit">Catat Aktivitas</button>
        </form>

        <h2>Edit Catatan</h2>
        <form method="post" action="${pageContext.request.contextPath}/followup">
            <input type="hidden" name="action" value="edit">
            <input type="number" name="followupId" placeholder="ID FollowUp" required><br>
            <textarea name="notes" placeholder="Catatan baru" required></textarea><br>
            <button type="submit">Simpan Catatan</button>
        </form>

        <p><a href="${pageContext.request.contextPath}/reminder">&laquo; Kembali ke Reminder &amp; Follow Up</a></p>
    </body>
</html>
