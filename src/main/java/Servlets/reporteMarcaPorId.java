package Servlets;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.HashMap;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import net.sf.jasperreports.engine.*;
import net.sf.jasperreports.engine.util.JRLoader;

@WebServlet(name = "reporteMarcaPorId", urlPatterns = {"/reporteMarcaPorId"})
public class reporteMarcaPorId extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Configuración DB
    private static final String DB_URL = "jdbc:postgresql://localhost:5432/Jagueraha";
    private static final String DB_USER = "postgres";
    private static final String DB_PASS = "admin";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;

        try {
            // Recibir parámetro
            String idParam = request.getParameter("id");
            if (idParam == null) {
                throw new ServletException("Debe enviar el parámetro 'id'");
            }
            int idMarca = Integer.parseInt(idParam);

            // Conectar a DB
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            // Cargar archivo .jasper
            InputStream reporteStream = getServletContext()
                    .getResourceAsStream("/WEB-INF/classes/reports/Marca_id.jasper");

            if (reporteStream == null) {
                throw new ServletException("No se encontró el archivo del reporte MarcaPorId.jasper");
            }

            JasperReport jasperReport = (JasperReport) JRLoader.loadObject(reporteStream);

            // Pasar parámetros
            HashMap<String, Object> params = new HashMap<>();
            params.put("ID_MARCA", idMarca);

            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, params, conn);

            // Respuesta PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=Marca_" + idMarca + ".pdf");

            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Error de conexión DB: " + e.getMessage(), e);
        } catch (JRException e) {
            throw new ServletException("Error generando el reporte MarcaPorId", e);
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException ignored) {}
        }
    }
}
