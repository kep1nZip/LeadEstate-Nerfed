<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.leadestate.model.User"%>
<%@page import="com.leadestate.model.Admin"%>
<%@page import="com.leadestate.model.Sales"%>
<%@page import="com.leadestate.model.Lead"%>
<%@page import="com.leadestate.model.Reminder"%>
<%@page import="com.leadestate.model.Report"%>
<%@page import="java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Test User / Admin / Sales - LeadEstate</title>
        <style>
            body { font-family: monospace; background:#1e1e1e; color:#e0e0e0; padding:20px; }
            h2 { color:#f0c419; border-bottom:1px solid #555; padding-bottom:5px; }
            h3 { color:#7ec8e3; margin-top:20px; }
            .ok   { color:#7CFC00; }
            .fail { color:#ff5555; }
            pre   { background:#111; padding:10px; border-radius:5px; overflow-x:auto; }
        </style>
    </head>
    <body>
        <h1>Test Kelas User / Admin / Sales — LeadEstate</h1>

        <%
            // =====================================================
            // TEST KELAS ADMIN
            // =====================================================
        %>
        <h2>1. Test Kelas Admin</h2>
        <%
            Admin admin = new Admin(1, "Rafi Admin", "rafi.admin@leadestate.com", "admin123");
        %>
        <pre>
Objek Admin   : <%= admin %>
Role Name     : <%= admin.getRoleName() %>
Access Level  : <%= admin.getAccessLevel() %>
        </pre>

        <h3>1.1 Test login()</h3>
        <pre>
Login benar (email & password cocok)   : <span class="<%= admin.login("rafi.admin@leadestate.com", "admin123") ? "ok" : "fail" %>"><%= admin.login("rafi.admin@leadestate.com", "admin123") %></span>
Login salah (password salah)           : <span class="<%= !admin.login("rafi.admin@leadestate.com", "salahPassword") ? "ok" : "fail" %>"><%= admin.login("rafi.admin@leadestate.com", "salahPassword") %></span>
        </pre>

        <h3>1.2 Test updateProfile()</h3>
        <%
            admin.updateProfile("Rafi Admin Updated", "rafi.updated@leadestate.com");
        %>
        <pre>
Setelah updateProfile: <%= admin %>
        </pre>

        <h3>1.3 Test viewDashboard(), viewLeads(), viewReminders()</h3>
        <%
            admin.viewDashboard();
            List<Lead> leadAdmin = admin.viewLeads();
            List<Reminder> reminderAdmin = admin.viewReminders();
        %>
        <pre>
Jumlah Lead (placeholder)     : <%= leadAdmin.size() %>
Jumlah Reminder (placeholder) : <%= reminderAdmin.size() %>
        </pre>

        <h3>1.4 Test method khusus Admin</h3>
        <%
            admin.manageUsers();
            admin.manageProperties();
            admin.assignLeadToSales(101, 2);
            admin.archiveData("Lead", 101);
            admin.archiveData("FollowUp", 55);
            Report reportAdmin = admin.viewAllReports();
        %>
        <pre>
manageUsers(), manageProperties(), assignLeadToSales(), archiveData() -> sukses dipanggil (cek console server untuk log)

Report Admin: <%= reportAdmin %>

Log Arsip Admin:
<%
    for (String log : Admin.getLogArsip()) {
        out.println("  " + log);
    }
%>
        </pre>

        <h3>1.5 Test logout()</h3>
        <% admin.logout(); %>
        <pre>logout() dipanggil -> cek console server</pre>


        <%
            // =====================================================
            // TEST KELAS SALES
            // =====================================================
        %>
        <h2>2. Test Kelas Sales</h2>
        <%
            Sales sales = new Sales(2, "Rafa Sales", "rafa.sales@leadestate.com", "sales123");
        %>
        <pre>
Objek Sales   : <%= sales %>
Role Name     : <%= sales.getRoleName() %>
Access Level  : <%= sales.getAccessLevel() %>
        </pre>

        <h3>2.1 Test login()</h3>
        <pre>
Login benar : <span class="<%= sales.login("rafa.sales@leadestate.com", "sales123") ? "ok" : "fail" %>"><%= sales.login("rafa.sales@leadestate.com", "sales123") %></span>
Login salah : <span class="<%= !sales.login("rafa.sales@leadestate.com", "salahLagi") ? "ok" : "fail" %>"><%= sales.login("rafa.sales@leadestate.com", "salahLagi") %></span>
        </pre>

        <h3>2.2 Test register()</h3>
        <%
            Sales salesBaru = new Sales(3, "", "", "");
            salesBaru.register("Sales Baru", "salesbaru@leadestate.com", "newpass123");
        %>
        <pre>
Setelah register: <%= salesBaru %>
        </pre>

        <h3>2.3 Test resetPassword()</h3>
        <%
            sales.resetPassword("rafa.sales@leadestate.com");
            sales.resetPassword("emailSalah@leadestate.com");
        %>
        <pre>resetPassword() dipanggil 2x (1 cocok, 1 tidak) -> cek console server</pre>

        <h3>2.4 Test viewDashboard(), viewMyLeads(), viewReminders()</h3>
        <%
            sales.viewDashboard();
            List<Lead> leadSales = sales.viewMyLeads();
            List<Reminder> reminderSales = sales.viewReminders();
        %>
        <pre>
Jumlah MyLeads (placeholder)  : <%= leadSales.size() %>
Jumlah Reminder (placeholder) : <%= reminderSales.size() %>
        </pre>

        <h3>2.5 Test method khusus Sales</h3>
        <%
            Lead leadBaru = new Lead();
            leadBaru.setId(201);
            leadBaru.setName("Budi Calon Pembeli");
            leadBaru.setPhone("08123456789");
            leadBaru.setEmail("budi@example.com");
            leadBaru.setPropertyId(10);

            sales.addLead(leadBaru);

            sales.doFollowUp(201);
            sales.updateLeadStatus(201, 5);

            Report reportSales = sales.viewMyPerformance();
            reportSales.tambahData("totalLead", 28);
            reportSales.tambahData("totalClosing", 5);
            reportSales.tambahData("closingRate", "83%");
        %>
        <pre>
Lead setelah addLead -> salesId = <%= leadBaru.getSalesId() %> (harus sama dengan id Sales = <%= sales.getId() %>)
Status cek: <span class="<%= leadBaru.getSalesId() == sales.getId() ? "ok" : "fail" %>"><%= leadBaru.getSalesId() == sales.getId() ? "OK" : "GAGAL" %></span>

Report Sales (sebelum tambahData) sudah dibuat: <%= reportSales.getTitle() %>
Report Sales (setelah tambahData) : <%= reportSales %>
        </pre>

        <h3>2.6 Test logout()</h3>
        <% sales.logout(); %>
        <pre>logout() dipanggil -> cek console server</pre>


        <%
            // =====================================================
            // TEST POLIMORFISME
            // =====================================================
        %>
        <h2>3. Test Polimorfisme (User reference)</h2>
        <%
            User[] daftarUser = { admin, sales };
        %>
        <pre>
<%
    for (User u : daftarUser) {
        out.println(u.getClass().getSimpleName()
                + " -> Role: " + u.getRoleName()
                + ", Access Level: " + u.getAccessLevel());
    }
%>
        </pre>

        <h2 class="ok">SELESAI TESTING</h2>
    </body>
</html>
