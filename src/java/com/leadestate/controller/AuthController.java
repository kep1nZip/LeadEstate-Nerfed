package com.leadestate.controller;

import com.leadestate.dao.UserDAO;
import com.leadestate.model.Admin;
import com.leadestate.model.Sales;
import com.leadestate.model.User;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Kelas AuthController.
 *
 * Servlet yang menangani seluruh proses autentikasi pada sistem
 * LeadEstate, sesuai dengan Fitur Manajemen Akses (User & Auth) pada
 * proposal:
 * <ul>
 *   <li>Login</li>
 *   <li>Register (Admin/Sales)</li>
 *   <li>Logout</li>
 *   <li>Forgot Password (versi sederhana)</li>
 * </ul>
 *
 * <p>Controller ini memanggil method-method yang sudah didefinisikan
 * pada kelas {@link User} (login, register, logout, resetPassword)
 * dan menggunakan {@link UserDAO} untuk mencari/menyimpan data User.</p>
 *
 * <p>Aksi (action) ditentukan melalui parameter request bernama
 * {@code action}, dikirim dari form pada halaman JSP, contoh:</p>
 * <pre>
 * &lt;form action="AuthController" method="post"&gt;
 *     &lt;input type="hidden" name="action" value="login" /&gt;
 *     ...
 * &lt;/form&gt;
 * </pre>
 *
 * <p><b>Catatan scope:</b> Pada class diagram, User.register() hanya
 * memiliki parameter (name, email, password) — belum ada field nomor
 * HP seperti pada user flow Register 3-step di proposal. Sehingga
 * pada controller ini, field nomor HP belum diproses. Jika field
 * tersebut ingin ditambahkan, perlu penyesuaian pada kelas User/Sales
 * terlebih dahulu.</p>
 *
 * <p>TODO: Saat Service layer dibuat, sebagian logika validasi pada
 * method handleLogin/handleRegister di bawah ini dapat dipindahkan ke
 * Service agar Controller lebih sederhana (tugas Controller cukup
 * menerima request &amp; menampilkan response).</p>
 */
@WebServlet(name = "AuthController", urlPatterns = {"/AuthController", "/login"})
public class AuthController extends HttpServlet {

    /** DAO untuk mengakses data User (Admin & Sales). */
    private UserDAO userDAO;

    /**
     * Inisialisasi servlet. Dipanggil sekali oleh container saat
     * servlet pertama kali dimuat.
     */
    @Override
    public void init() throws ServletException {
        this.userDAO = new UserDAO();
    }

    /**
     * Menangani request POST. Seluruh aksi autentikasi (login,
     * register, logout, forgotPassword) dikirim melalui POST dari
     * form pada halaman JSP, dibedakan berdasarkan parameter
     * {@code action}.
     *
     * @param request  request dari client.
     * @param response response ke client.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "";
        }

        switch (action) {
            case "login":
                handleLogin(request, response);
                break;
            case "register":
                handleRegister(request, response);
                break;
            case "logout":
                handleLogout(request, response);
                break;
            case "forgotPassword":
                handleForgotPassword(request, response);
                break;
            default:
                // Aksi tidak dikenali -> arahkan kembali ke halaman login.
                response.sendRedirect("index.jsp");
                break;
        }
    }

    /**
     * Menangani request GET.
     *
     * Logout biasanya diakses melalui tautan (link, method GET),
     * sehingga ditangani khusus di sini. Aksi lain (login, register,
     * forgotPassword) tetap diarahkan ke doPost agar logikanya tidak
     * duplikat.
     *
     * @param request  request dari client.
     * @param response response ke client.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("logout".equals(action)) {
            handleLogout(request, response);
        } else {
            doPost(request, response);
        }
    }

    // =========================================================================
    // HANDLER PER AKSI
    // =========================================================================

    /**
     * Menangani proses login.
     *
     * Alur:
     * <ol>
     *   <li>Cari User berdasarkan email via {@code userDAO.findByEmail()}.</li>
     *   <li>Jika ditemukan, validasi password via {@code user.login()}.</li>
     *   <li>Jika berhasil, simpan User &amp; role ke session, lalu
     *       arahkan ke dashboard sesuai role.</li>
     *   <li>Jika gagal, tampilkan pesan error di login.jsp.</li>
     * </ol>
     *
     * @param request  request dari client (parameter: email, password).
     * @param response response ke client.
     */
    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        User user = userDAO.findByEmail(email);

        if (user != null && user.login(email, password)) {
            HttpSession session = request.getSession();

            // Attribute lengkap untuk User yang sedang login.
            // "user"/"role"   : dipakai oleh AuthController sendiri (handleLogout).
            // "userId"        : dipakai DashboardController, ReportController,
            //                   UserManagementController (cek login & role check).
            // "roleId"        : dipakai DashboardController, ReportController,
            //                   UserManagementController (cek roleId == Admin.ROLE_ID).
            // "namaUser"      : dipakai DashboardController, UserManagementController
            //                   (ditampilkan di header JSP).
            // "userLogin"     : dipakai ReminderController, FollowUpController
            //                   (butuh objek User lengkap, misal getId()).
            session.setAttribute("user", user);
            session.setAttribute("role", user.getRoleName());
            session.setAttribute("userId", user.getId());
            session.setAttribute("roleId", user.getRoleId());
            session.setAttribute("namaUser", user.getName());
            session.setAttribute("userLogin", user);

            // Arahkan ke dashboard sesuai role (Admin/Sales).
            if (Admin.ROLE_NAME.equalsIgnoreCase(user.getRoleName())) {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            } else if (Sales.ROLE_NAME.equalsIgnoreCase(user.getRoleName())) {
                response.sendRedirect(request.getContextPath() + "/reminder");
            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            }
        } else {
            request.setAttribute("errorMessage", "Email atau password salah.");
            request.getRequestDispatcher("index.jsp").forward(request, response);
        }
    }

    /**
     * Menangani proses registrasi User baru (Admin atau Sales).
     *
     * Alur:
     * <ol>
     *   <li>Validasi field wajib (nama, email, password) tidak kosong.</li>
     *   <li>Validasi konfirmasi password sama dengan password.</li>
     *   <li>Validasi email belum terdaftar via {@code userDAO.isEmailExist()}.</li>
     *   <li>Buat objek Admin/Sales sesuai parameter {@code role}.</li>
     *   <li>Panggil {@code user.register(name, email, password)} sesuai
     *       method pada class diagram, lalu simpan via
     *       {@code userDAO.save()}.</li>
     * </ol>
     *
     * @param request  request dari client (parameter: name, email,
     *                 password, confirmPassword, role).
     * @param response response ke client.
     */
    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String role = request.getParameter("role"); // "Admin" atau "Sales"

        // 1. Validasi field wajib
        if (isEmpty(name) || isEmpty(email) || isEmpty(password)) {
            request.setAttribute("errorMessage", "Nama, email, dan password wajib diisi.");
            request.setAttribute("activeTab", "register");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        // 2. Validasi konfirmasi password
        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Konfirmasi password tidak sama dengan password.");
            request.setAttribute("activeTab", "register");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        // 3. Validasi email belum terdaftar
        if (userDAO.isEmailExist(email)) {
            request.setAttribute("errorMessage", "Email sudah terdaftar, silakan gunakan email lain.");
            request.setAttribute("activeTab", "register");
            request.getRequestDispatcher("index.jsp").forward(request, response);
            return;
        }

        // 4. Buat objek User sesuai role yang dipilih.
        //    id di-set 0 dahulu, akan digenerate otomatis oleh UserDAO.save().
        User userBaru;
        if (Admin.ROLE_NAME.equalsIgnoreCase(role)) {
            userBaru = new Admin(0, name, email, password);
        } else {
            // Default ke Sales jika role tidak dikenali / dipilih Sales.
            userBaru = new Sales(0, name, email, password);
        }

        // 5. Panggil register() sesuai method pada class diagram User.
        userBaru.register(name, email, password);

        // 6. Simpan User baru via DAO.
        userDAO.save(userBaru);

        request.setAttribute("successMessage", "Registrasi berhasil! Silakan login.");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    /**
     * Menangani proses logout.
     *
     * Jika ada User yang sedang login (tersimpan di session), method
     * {@code user.logout()} dipanggil terlebih dahulu (sesuai class
     * diagram), kemudian session di-invalidate dan user diarahkan
     * kembali ke halaman login.
     *
     * @param request  request dari client.
     * @param response response ke client.
     */
    private void handleLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);

        if (session != null) {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                user.logout();
            }
            session.invalidate();
        }

        response.sendRedirect("index.jsp");
    }

    /**
     * Menangani proses lupa password (versi sederhana).
     *
     * Mencari User berdasarkan email, lalu memanggil
     * {@code user.resetPassword(email)} sesuai method pada class
     * diagram User.
     *
     * <p>TODO: Implementasi OTP 6 digit (berlaku 5 menit) sesuai user
     * flow pada proposal akan ditambahkan di lapisan Service saat
     * Service/Database tersedia. Untuk saat ini, method ini hanya
     * memanggil {@code resetPassword()} placeholder pada User.</p>
     *
     * @param request  request dari client (parameter: email).
     * @param response response ke client.
     */
    private void handleForgotPassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        User user = userDAO.findByEmail(email);

        if (user != null) {
            user.resetPassword(email);
            request.setAttribute("successMessage",
                    "Instruksi reset password telah dikirim ke email Anda.");
        } else {
            request.setAttribute("errorMessage", "Email tidak ditemukan.");
        }

        request.setAttribute("activeTab", "login");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    // =========================================================================
    // UTILITAS
    // =========================================================================

    /**
     * Memeriksa apakah sebuah String null atau kosong (setelah di-trim).
     *
     * @param value String yang akan diperiksa.
     * @return true jika null atau kosong, false jika ada isinya.
     */
    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }
}