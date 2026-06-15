package com.leadestate.dao;

import com.leadestate.model.Admin;
import com.leadestate.model.Sales;
import com.leadestate.model.User;

import java.util.ArrayList;
import java.util.List;

/**
 * Kelas UserDAO.
 *
 * Data Access Object (DAO) untuk entity User (mencakup turunannya:
 * Admin dan Sales) pada sistem LeadEstate.
 *
 * <p>Bertugas menyediakan operasi pencarian, penyimpanan, perubahan,
 * dan penghapusan data User yang akan digunakan oleh
 * Controller (misalnya AuthController) maupun kelas lain yang
 * membutuhkan data User.</p>
 *
 * <p><b>Catatan implementasi:</b> Karena lapisan Database/JDBC belum
 * dibuat, data User untuk sementara disimpan dalam {@code static
 * List<User>} (in-memory) lengkap dengan beberapa data dummy (seed)
 * agar AuthController dapat langsung diuji (login/register) tanpa
 * perlu Database. Seluruh method di bawah ini ditulis dengan asumsi
 * pola yang sama akan dipakai saat diganti ke JDBC, sehingga
 * Controller tidak perlu banyak berubah.</p>
 *
 * <p>TODO: Ganti seluruh implementasi {@code daftarUser} (in-memory)
 * pada kelas ini dengan query JDBC ke tabel {@code user} saat lapisan
 * Database sudah tersedia. Contoh: findByEmail() akan menjadi
 * {@code SELECT * FROM user WHERE email = ?}.</p>
 */
public class UserDAO {

    /*
     * Penyimpanan sementara di memori (in-memory), menggantikan tabel
     * "user" pada database. Diisi beberapa data dummy (seed) agar
     * fitur login bisa langsung dicoba dari AuthController/JSP.
     */
    private static List<User> daftarUser = new ArrayList<>();
    private static int nextId = 1;

    /*
     * Blok static initializer: mengisi data dummy/seed untuk Admin
     * dan Sales. TODO: hapus seed ini setelah Database tersedia,
     * karena data akan diisi melalui proses register() yang
     * sesungguhnya.
     */
    static {
        daftarUser.add(new Admin(nextId++, "Admin Utama", "admin@leadestate.com", "admin123"));
        daftarUser.add(new Sales(nextId++, "Budi Wicaksono", "budi.sales@leadestate.com", "sales123"));
        daftarUser.add(new Sales(nextId++, "Sari Rahayu", "sari.sales@leadestate.com", "sales123"));
    }

    // ===== Constructor =====

    /**
     * Constructor default.
     *
     * TODO: Saat Database tersedia, constructor ini dapat digunakan
     * untuk menerima/membuka Connection JDBC, contoh:
     * {@code public UserDAO(Connection conn) { this.conn = conn; }}
     */
    public UserDAO() {
    }

    // ===== Method pencarian (READ) =====

    /**
     * Mengambil seluruh data User yang tersimpan (Admin & Sales).
     *
     * TODO: Ganti dengan query {@code SELECT * FROM user} saat
     * Database sudah tersedia.
     *
     * @return List berisi seluruh objek User.
     */
    public List<User> findAll() {
        return daftarUser;
    }

    /**
     * Mencari User berdasarkan id.
     *
     * TODO: Ganti dengan query
     * {@code SELECT * FROM user WHERE id = ?} saat Database sudah
     * tersedia.
     *
     * @param id id User yang dicari.
     * @return objek User jika ditemukan, atau {@code null} jika tidak ada.
     */
    public User findById(int id) {
        for (User user : daftarUser) {
            if (user.getId() == id) {
                return user;
            }
        }
        return null;
    }

    /**
     * Mencari User berdasarkan email.
     * Digunakan oleh AuthController untuk proses login dan
     * validasi pendaftaran (cek email sudah terdaftar atau belum).
     *
     * TODO: Ganti dengan query
     * {@code SELECT * FROM user WHERE email = ?} saat Database sudah
     * tersedia.
     *
     * @param email email User yang dicari.
     * @return objek User jika ditemukan, atau {@code null} jika tidak ada.
     */
    public User findByEmail(String email) {
        if (email == null) {
            return null;
        }
        for (User user : daftarUser) {
            if (email.equalsIgnoreCase(user.getEmail())) {
                return user;
            }
        }
        return null;
    }

    /**
     * Mencari seluruh User berdasarkan nama role-nya
     * (misalnya "Admin" atau "Sales").
     *
     * Berguna untuk fitur Admin.manageUsers() (menampilkan daftar
     * Sales) maupun kebutuhan lain yang memfilter User berdasarkan
     * role.
     *
     * TODO: Ganti dengan query
     * {@code SELECT * FROM user WHERE roleId = ?} saat Database sudah
     * tersedia.
     *
     * @param roleName nama role yang dicari (contoh: "Sales").
     * @return List berisi User yang memiliki role sesuai roleName.
     */
    public List<User> findByRole(String roleName) {
        List<User> hasil = new ArrayList<>();
        for (User user : daftarUser) {
            if (user.getRoleName().equalsIgnoreCase(roleName)) {
                hasil.add(user);
            }
        }
        return hasil;
    }

    /**
     * Memeriksa apakah sebuah email sudah terdaftar pada sistem.
     * Digunakan oleh AuthController.handleRegister() sebelum
     * menyimpan User baru, agar tidak ada email yang duplikat.
     *
     * @param email email yang akan diperiksa.
     * @return true jika email sudah terdaftar, false jika belum.
     */
    public boolean isEmailExist(String email) {
        return findByEmail(email) != null;
    }

    // ===== Method penyimpanan & perubahan (CREATE, UPDATE, DELETE) =====

    /**
     * Menyimpan User baru ke dalam daftarUser.
     *
     * Jika {@code user.getId()} masih 0 (belum di-set), id baru akan
     * digenerate otomatis menggunakan {@code nextId}. Jika id sudah
     * di-set (misalnya hasil baca dari Database), id tersebut akan
     * dipakai apa adanya.
     *
     * TODO: Ganti dengan
     * {@code INSERT INTO user (name, email, password, roleId) VALUES (...)}
     * saat Database sudah tersedia, lalu ambil generated id-nya.
     *
     * @param user objek User (Admin/Sales) yang akan disimpan.
     */
    public void save(User user) {
        if (user == null) {
            System.out.println("[UserDAO] User tidak boleh null.");
            return;
        }
        if (user.getId() == 0) {
            user.setId(nextId);
            nextId++;
        }
        daftarUser.add(user);
        System.out.println("[UserDAO] User baru disimpan: " + user);
    }

    /**
     * Memperbarui data User yang sudah ada berdasarkan id-nya.
     *
     * TODO: Ganti dengan
     * {@code UPDATE user SET name=?, email=?, password=?, roleId=? WHERE id=?}
     * saat Database sudah tersedia.
     *
     * @param user objek User dengan data terbaru (id harus sudah ada).
     * @return true jika berhasil diperbarui, false jika User dengan
     *         id tersebut tidak ditemukan.
     */
    public boolean update(User user) {
        if (user == null) {
            return false;
        }
        for (int i = 0; i < daftarUser.size(); i++) {
            if (daftarUser.get(i).getId() == user.getId()) {
                daftarUser.set(i, user);
                System.out.println("[UserDAO] User id=" + user.getId() + " berhasil diperbarui.");
                return true;
            }
        }
        System.out.println("[UserDAO] User id=" + user.getId() + " tidak ditemukan untuk diperbarui.");
        return false;
    }

    /**
     * Menghapus User berdasarkan id.
     *
     * TODO: Ganti dengan {@code DELETE FROM user WHERE id = ?} saat
     * Database sudah tersedia.
     *
     * @param id id User yang akan dihapus.
     * @return true jika berhasil dihapus, false jika tidak ditemukan.
     */
    public boolean delete(int id) {
        for (int i = 0; i < daftarUser.size(); i++) {
            if (daftarUser.get(i).getId() == id) {
                daftarUser.remove(i);
                System.out.println("[UserDAO] User id=" + id + " berhasil dihapus.");
                return true;
            }
        }
        System.out.println("[UserDAO] User id=" + id + " tidak ditemukan untuk dihapus.");
        return false;
    }
}
