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

@WebServlet(name = "reportePersonalesPorId", urlPatterns = {"/reportePersonalesPorId"})
public class reportePersonalesPorId extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String DB_URL = "jdbc:postgresql://localhost:5432/Jagueraha";
    private static final String DB_USER = "postgres";
    private static final String DB_PASS = "admin";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Connection conn = null;

        try {
            String idParam = request.getParameter("id");
            if (idParam == null) {
                throw new ServletException("Debe enviar el parámetro 'id'");
            }
            int idPersonal = Integer.parseInt(idParam);

            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            InputStream reporteStream = getServletContext()
                    .getResourceAsStream("/WEB-INF/classes/reports/personales_id.jasper");

            if (reporteStream == null) {
                throw new ServletException("No se encontró el archivo del reporte Personales_id.jrxml");
            }

            JasperReport jasperReport = (JasperReport) JRLoader.loadObject(reporteStream);

            HashMap<String, Object> params = new HashMap<>();
            params.put("PERSONAL_ID", idPersonal);

            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, params, conn);

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=Personal_" + idPersonal + ".pdf");

            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Error en la conexión a la base de datos: " + e.getMessage(), e);
        } catch (JRException e) {
            throw new ServletException("Error generando el reporte PersonalesPorId", e);
        } catch (NumberFormatException e) {
            throw new ServletException("El parámetro 'id' debe ser un número válido.", e);
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }
}
