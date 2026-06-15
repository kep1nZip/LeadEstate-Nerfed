<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.leadestate.model.User"%>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Dashboard Admin - LeadEstate</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
    <div class="container my-5">
        <div class="card shadow">
            <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center">
                <h4 class="mb-0">Dashboard Admin</h4>
                <a href="<%= request.getContextPath() %>/AuthController?action=logout"
                   class="btn btn-light btn-sm">Logout</a>
            </div>
            <div class="card-body">
                <p>Login berhasil! Selamat datang, <strong><%= user.getName() %></strong>.</p>
                <ul>
                    <li>ID: <%= user.getId() %></li>
                    <li>Email: <%= user.getEmail() %></li>
                    <li>Role: <%= user.getRoleName() %></li>
                    <li>Access Level: <%= user.getAccessLevel() %></li>
                </ul>
                <p class="text-muted small mb-0">
                    Halaman ini placeholder untuk menguji alur login Admin
                    (AuthController + UserDAO). Fitur dashboard sesungguhnya
                    (KPI, grafik tren, top sales, dll) belum dikerjakan.
                </p>
            </div>
        </div>
    </div>
</body>
</html>
