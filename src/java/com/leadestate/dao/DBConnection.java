package com.leadestate.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Kelas utilitas untuk membuka koneksi ke database MySQL/MariaDB
 * `leadestate` (lihat leadestate_v2.sql).
 *
 * Semua DAO akan memanggil DBConnection.getConnection() untuk
 * mendapatkan koneksi baru, lalu menutupnya sendiri (try-with-resources)
 * setelah selesai query.
 *
 * TODO: Sesuaikan URL, USER, dan PASSWORD dengan konfigurasi
 * database lokal kalian (XAMPP/Laragon/dll).
 */
public class DBConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3307/leadestate?useSSL=false&serverTimezone=Asia/Jakarta";
    private static final String USER = "root";
    private static final String PASSWORD = "";

    /**
     * Mendapatkan koneksi baru ke database leadestate.
     *
     * @return objek Connection yang aktif.
     * @throws SQLException jika koneksi gagal (cek URL/USER/PASSWORD,
     *         atau pastikan driver MySQL Connector/J sudah ditambahkan
     *         ke Libraries project).
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}