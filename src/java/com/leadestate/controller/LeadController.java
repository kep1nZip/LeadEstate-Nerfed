package com.leadestate.controller;

import com.leadestate.dao.LeadDAO;
import com.leadestate.dao.LeadStatusDAO;
import com.leadestate.dao.PropertyDAO;
import com.leadestate.model.Lead;
import com.leadestate.model.LeadStatus;
import com.leadestate.model.Property;

import java.io.IOException;
import java.util.List;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Controller (Servlet) untuk fitur Core Lead Management (Data Lead).
 *
 * Menangani:
 * - list   : menampilkan daftar Lead (opsional filter salesId/statusId)
 * - detail : menampilkan detail satu Lead beserta Property & LeadStatus terkait
 * - add    : menambah Lead baru
 * - edit   : mengubah data Lead
 * - changeStatus : mengubah statusId Lead (memanggil validateStatus & notifySalesOfChange)
 * - delete : menghapus Lead
 *
 * Catatan implementasi:
 * Method Lead.save(), Lead.validateDate(), dan Lead.changeStatus() pada
 * tahap POJO hanya berisi println/placeholder (belum terhubung DAO).
 * Controller ini TETAP memanggil method-method tersebut untuk validasi
 * (validateDate(), validateStatus()) dan notifikasi (notifySalesOfChange()),
 * namun PENYIMPANAN SESUNGGUHNYA dilakukan lewat LeadDAO secara langsung
 * (leadDAO.save()/update()/updateStatus()/delete()).
 *
 * Halaman JSP yang dituju (dataLead.jsp, leadForm.jsp, leadDetail.jsp)
 * belum dibuat — silakan dibuat oleh bagian Data Lead di Web Pages.
 */
@WebServlet(name = "LeadController", urlPatterns = {"/lead"})
public class LeadController extends HttpServlet {

    private final LeadDAO leadDAO = new LeadDAO();
    private final PropertyDAO propertyDAO = new PropertyDAO();
    private final LeadStatusDAO leadStatusDAO = new LeadStatusDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "detail":
                showDetail(request, response);
                break;
            case "delete":
                delete(request, response);
                break;
            case "form":
                showForm(request, response);
                break;
            default:
                showList(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "";
        }

        switch (action) {
            case "add":
                addLead(request, response);
                break;
            case "edit":
                editLead(request, response);
                break;
            case "changeStatus":
                changeStatus(request, response);
                break;
            default:
                response.sendRedirect("lead");
                break;
        }
    }

    /**
     * Menampilkan daftar Lead. Mendukung filter opsional lewat parameter
     * request "salesId" dan/atau "statusId".
     *
     * Forward ke: /dataLead.jsp
     */
    private void showList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String salesIdParam = request.getParameter("salesId");
        String statusIdParam = request.getParameter("statusId");

        List<Lead> daftarLead;
        if (salesIdParam != null && !salesIdParam.isEmpty()) {
            daftarLead = leadDAO.findBySalesId(Integer.parseInt(salesIdParam));
        } else if (statusIdParam != null && !statusIdParam.isEmpty()) {
            daftarLead = leadDAO.findByStatusId(Integer.parseInt(statusIdParam));
        } else {
            daftarLead = leadDAO.findAll();
        }

        request.setAttribute("daftarLead", daftarLead);
        request.setAttribute("daftarProperty", propertyDAO.findAll());
        request.setAttribute("daftarStatus", leadStatusDAO.findAll());

        RequestDispatcher rd = request.getRequestDispatcher("/dataLead.jsp");
        rd.forward(request, response);
    }

    /**
     * Menyiapkan data untuk form tambah/edit Lead (daftar Property & LeadStatus
     * untuk dropdown, serta data Lead jika sedang mode edit).
     *
     * Forward ke: /leadForm.jsp
     */
    private void showForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            Lead lead = leadDAO.findById(Integer.parseInt(idParam));
            if (lead == null) {
                request.setAttribute("errorMessage", "Lead tidak ditemukan.");
            }
            request.setAttribute("lead", lead);
        }

        request.setAttribute("daftarProperty", propertyDAO.findAll());
        request.setAttribute("daftarStatus", leadStatusDAO.findAll());

        RequestDispatcher rd = request.getRequestDispatcher("/leadForm.jsp");
        rd.forward(request, response);
    }

    /**
     * Menampilkan detail satu Lead beserta Property dan LeadStatus terkait.
     *
     * Forward ke: /leadDetail.jsp
     */
    private void showDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Lead lead = leadDAO.findById(id);

        if (lead == null) {
            request.setAttribute("errorMessage", "Lead dengan id=" + id + " tidak ditemukan.");
            RequestDispatcher rd = request.getRequestDispatcher("/dataLead.jsp");
            rd.forward(request, response);
            return;
        }

        Property property = propertyDAO.findById(lead.getPropertyId());
        LeadStatus status = leadStatusDAO.findById(lead.getStatusId());

        // TODO: isi lead.setDaftarFollowUp(followUpDAO.findByLeadId(lead.getId()))
        //       setelah FollowUpDAO selesai dibuat, agar timeline follow-up
        //       dapat ditampilkan di leadDetail.jsp.

        request.setAttribute("lead", lead);
        request.setAttribute("property", property);
        request.setAttribute("status", status);

        RequestDispatcher rd = request.getRequestDispatcher("/leadDetail.jsp");
        rd.forward(request, response);
    }

    /**
     * Menambahkan Lead baru.
     *
     * Alur: bentuk objek Lead dari parameter form -> inputData() ->
     * validateDate() -> jika valid, leadDAO.save().
     */
    private void addLead(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Lead lead = new Lead();
        lead.setSalesId(parseIntOrZero(request.getParameter("salesId")));
        lead.setStatusId(parseIntOrZero(request.getParameter("statusId")));
        lead.setSource(request.getParameter("source"));

        // inputData() mengisi name, email, phone, propertyId sekaligus
        // melakukan validasi dasar (lihat Lead.java).
        lead.inputData(
                request.getParameter("name"),
                request.getParameter("email"),
                request.getParameter("phone"),
                parseIntOrZero(request.getParameter("propertyId"))
        );

        if (!lead.validateDate()) {
            request.setAttribute("errorMessage", "Data lead tidak valid. Periksa kembali isian form.");
            request.setAttribute("daftarProperty", propertyDAO.findAll());
            request.setAttribute("daftarStatus", leadStatusDAO.findAll());
            RequestDispatcher rd = request.getRequestDispatcher("/leadForm.jsp");
            rd.forward(request, response);
            return;
        }

        boolean berhasil = leadDAO.save(lead);
        if (!berhasil) {
            request.setAttribute("errorMessage", "Gagal menyimpan lead ke database.");
        }

        response.sendRedirect("lead");
    }

    /**
     * Mengubah data Lead yang sudah ada (kecuali statusId, lihat changeStatus()).
     */
    private void editLead(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = parseIntOrZero(request.getParameter("id"));
        Lead lead = leadDAO.findById(id);

        if (lead == null) {
            request.setAttribute("errorMessage", "Lead dengan id=" + id + " tidak ditemukan.");
            response.sendRedirect("lead");
            return;
        }

        lead.inputData(
                request.getParameter("name"),
                request.getParameter("email"),
                request.getParameter("phone"),
                parseIntOrZero(request.getParameter("propertyId"))
        );
        lead.setSalesId(parseIntOrZero(request.getParameter("salesId")));
        lead.setSource(request.getParameter("source"));

        if (!lead.validateDate()) {
            request.setAttribute("errorMessage", "Data lead tidak valid. Periksa kembali isian form.");
            request.setAttribute("lead", lead);
            request.setAttribute("daftarProperty", propertyDAO.findAll());
            request.setAttribute("daftarStatus", leadStatusDAO.findAll());
            RequestDispatcher rd = request.getRequestDispatcher("/leadForm.jsp");
            rd.forward(request, response);
            return;
        }

        leadDAO.update(lead);
        response.sendRedirect("lead?action=detail&id=" + lead.getId());
    }

    /**
     * Mengubah status Lead.
     *
     * Alur: ambil Lead -> validateStatus(newStatusId) -> jika valid,
     * leadDAO.updateStatus() -> catat riwayat via LeadStatus.saveHistory()
     * (dipanggil di dalam Lead.changeStatus()) -> notifySalesOfChange().
     *
     * Catatan: Lead.changeStatus() di model TIDAK menyimpan ke database
     * (masih placeholder println), jadi controller memanggil
     * leadDAO.updateStatus() secara terpisah setelah validasi.
     */
    private void changeStatus(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = parseIntOrZero(request.getParameter("id"));
        int newStatusId = parseIntOrZero(request.getParameter("statusId"));

        Lead lead = leadDAO.findById(id);
        if (lead == null) {
            request.setAttribute("errorMessage", "Lead dengan id=" + id + " tidak ditemukan.");
            response.sendRedirect("lead");
            return;
        }

        if (!lead.validateStatus(newStatusId)) {
            request.setAttribute("errorMessage", "Status baru tidak valid.");
            response.sendRedirect("lead?action=detail&id=" + id);
            return;
        }

        // changeStatus() di model akan: mencatat riwayat (LeadStatus.saveHistory),
        // memperbarui field statusId pada objek lead di memori, dan memanggil
        // notifySalesOfChange().
        lead.changeStatus(newStatusId);

        // Simpan perubahan statusId ke database.
        leadDAO.updateStatus(id, newStatusId);

        response.sendRedirect("lead?action=detail&id=" + id);
    }

    /**
     * Menghapus Lead berdasarkan id (FollowUp & Reminder terkait ikut
     * terhapus otomatis lewat ON DELETE CASCADE pada database).
     */
    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = parseIntOrZero(request.getParameter("id"));
        leadDAO.delete(id);
        response.sendRedirect("lead");
    }

    // ===== Helper =====

    /**
     * Mengubah String menjadi int. Mengembalikan 0 jika String null,
     * kosong, atau tidak bisa di-parse, agar controller tidak crash
     * akibat NumberFormatException dari input form yang kosong.
     */
    private int parseIntOrZero(String value) {
        if (value == null || value.trim().isEmpty()) {
            return 0;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}