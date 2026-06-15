<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Pesan & tab aktif dikirim oleh AuthController via request.setAttribute()
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    String activeTab = (String) request.getAttribute("activeTab");
    if (activeTab == null) {
        activeTab = "login";
    }
    boolean loginActive = "login".equals(activeTab);
    boolean registerActive = "register".equals(activeTab);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>LeadEstate - Login</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
    <div class="container my-5" style="max-width:480px;">
        <h3 class="text-center mb-3">LeadEstate</h3>

        <% if (errorMessage != null) { %>
        <div class="alert alert-danger text-center"><%= errorMessage %></div>
        <% } %>
        <% if (successMessage != null) { %>
        <div class="alert alert-success text-center"><%= successMessage %></div>
        <% } %>

        <div class="card shadow">
            <div class="card-header bg-primary text-white p-0">
                <ul class="nav nav-tabs nav-fill" id="authTab" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link <%= loginActive ? "active" : "" %>"
                                id="login-tab" data-bs-toggle="tab" data-bs-target="#login-pane"
                                type="button" role="tab">Login</button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link <%= registerActive ? "active" : "" %>"
                                id="register-tab" data-bs-toggle="tab" data-bs-target="#register-pane"
                                type="button" role="tab">Register</button>
                    </li>
                </ul>
            </div>
            <div class="card-body">
                <div class="tab-content" id="authTabContent">

                    <!-- ===== TAB LOGIN ===== -->
                    <div class="tab-pane fade <%= loginActive ? "show active" : "" %>"
                         id="login-pane" role="tabpanel">
                        <form method="POST" action="<%= request.getContextPath() %>/AuthController">
                            <input type="hidden" name="action" value="login">
                            <div class="form-floating mb-3">
                                <input type="email" class="form-control" name="email"
                                       placeholder="Email" required>
                                <label>Email</label>
                            </div>
                            <div class="form-floating mb-3">
                                <input type="password" class="form-control" name="password"
                                       placeholder="Password" required>
                                <label>Password</label>
                            </div>
                            <button type="submit" class="btn btn-primary w-100">Login</button>
                        </form>

                        <hr>
                        <p class="text-muted small mb-1">Akun untuk testing (seed data UserDAO):</p>
                        <ul class="text-muted small mb-0">
                            <li>Admin &mdash; admin@leadestate.com / admin123</li>
                            <li>Sales &mdash; budi.sales@leadestate.com / sales123</li>
                            <li>Sales &mdash; sari.sales@leadestate.com / sales123</li>
                        </ul>
                    </div>

                    <!-- ===== TAB REGISTER ===== -->
                    <div class="tab-pane fade <%= registerActive ? "show active" : "" %>"
                         id="register-pane" role="tabpanel">
                        <form method="POST" action="<%= request.getContextPath() %>/AuthController">
                            <input type="hidden" name="action" value="register">
                            <div class="form-floating mb-3">
                                <input type="text" class="form-control" name="name"
                                       placeholder="Nama" required>
                                <label>Nama</label>
                            </div>
                            <div class="form-floating mb-3">
                                <input type="email" class="form-control" name="email"
                                       placeholder="Email" required>
                                <label>Email</label>
                            </div>
                            <div class="form-floating mb-3">
                                <input type="password" class="form-control" name="password"
                                       placeholder="Password" required>
                                <label>Password</label>
                            </div>
                            <div class="form-floating mb-3">
                                <input type="password" class="form-control" name="confirmPassword"
                                       placeholder="Konfirmasi Password" required>
                                <label>Konfirmasi Password</label>
                            </div>
                            <div class="form-floating mb-3">
                                <select class="form-select" name="role">
                                    <option value="Sales">Sales</option>
                                    <option value="Admin">Admin</option>
                                </select>
                                <label>Role</label>
                            </div>
                            <button type="submit" class="btn btn-success w-100">Register</button>
                        </form>
                    </div>

                </div>
            </div>
        </div>

        <p class="text-center text-muted small mt-3">
            Halaman ini untuk testing AuthController + UserDAO.
            Setelah login berhasil, akan diarahkan ke dashboard sesuai role.
        </p>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
