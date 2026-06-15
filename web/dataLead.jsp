<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.leadestate.model.Lead"%>
<%@page import="com.leadestate.model.Property"%>
<%@page import="com.leadestate.model.LeadStatus"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>[DEBUG] Data Lead</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 30px; }
            table { border-collapse: collapse; width: 100%; margin-bottom: 20px; }
            th, td { border: 1px solid #999; padding: 6px; text-align: left; font-size: 14px; }
            th { background: #eee; }
            .error { color: red; font-weight: bold; }
            a.btn { padding: 2px 6px; border: 1px solid #555; text-decoration: none; color: #000; margin-right: 4px; }
        </style>
    </head>
    <body>
        <h1>[DEBUG] Data Lead</h1>
        <p><em>Halaman ini sementara, hanya untuk testing LeadController. Akan diganti dengan tampilan asli.</em></p>

        <% if (request.getAttribute("errorMessage") != null) { %>
            <p class="error"><%= request.getAttribute("errorMessage") %></p>
        <% } %>

        <p><a class="btn" href="lead?action=form">+ Tambah Lead</a></p>

        <%
            List<Lead> daftarLead = (List<Lead>) request.getAttribute("daftarLead");
            List<Property> daftarProperty = (List<Property>) request.getAttribute("daftarProperty");
            List<LeadStatus> daftarStatus = (List<LeadStatus>) request.getAttribute("daftarStatus");
        %>

        <h2>Daftar Lead (<%= daftarLead != null ? daftarLead.size() : 0 %>)</h2>
        <table>
            <tr>
                <th>ID</th><th>Nama</th><th>Telepon</th><th>Email</th>
                <th>PropertyId</th><th>SalesId</th><th>StatusId</th><th>Source</th><th>Aksi</th>
            </tr>
            <% if (daftarLead != null) { for (Lead l : daftarLead) { %>
            <tr>
                <td><%= l.getId() %></td>
                <td><%= l.getName() %></td>
                <td><%= l.getPhone() %></td>
                <td><%= l.getEmail() %></td>
                <td><%= l.getPropertyId() %></td>
                <td><%= l.getSalesId() %></td>
                <td><%= l.getStatusId() %></td>
                <td><%= l.getSource() %></td>
                <td>
                    <a class="btn" href="lead?action=detail&id=<%= l.getId() %>">Detail</a>
                    <a class="btn" href="lead?action=form&id=<%= l.getId() %>">Edit</a>
                    <a class="btn" href="lead?action=delete&id=<%= l.getId() %>"
                       onclick="return confirm('Hapus lead ini?');">Hapus</a>
                </td>
            </tr>
            <% } } %>
        </table>

        <h2>Daftar Property (<%= daftarProperty != null ? daftarProperty.size() : 0 %>)</h2>
        <table>
            <tr><th>ID</th><th>Nama</th><th>Lokasi</th><th>Harga</th></tr>
            <% if (daftarProperty != null) { for (Property p : daftarProperty) { %>
            <tr>
                <td><%= p.getId() %></td><td><%= p.getName() %></td>
                <td><%= p.getLocation() %></td><td><%= p.getPrice() %></td>
            </tr>
            <% } } %>
        </table>

        <h2>Daftar Lead Status (<%= daftarStatus != null ? daftarStatus.size() : 0 %>)</h2>
        <table>
            <tr><th>ID</th><th>Nama Status</th></tr>
            <% if (daftarStatus != null) { for (LeadStatus s : daftarStatus) { %>
            <tr>
                <td><%= s.getId() %></td><td><%= s.getStatusName() %></td>
            </tr>
            <% } } %>
        </table>
    </body>
</html>
