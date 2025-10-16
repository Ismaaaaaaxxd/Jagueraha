package Servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.HashMap;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.InputStream;
import java.sql.SQLException;

import net.sf.jasperreports.engine.*;
import net.sf.jasperreports.engine.export.JRPdfExporter;
import net.sf.jasperreports.engine.util.JRLoader;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;

@WebServlet(name = "reporteMantenimientos", urlPatterns = {"/reporteMantenimientos"})
public class reporteMantenimientos extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Configuración de la base de datos
    private static final String DB_URL = "jdbc:postgresql://localhost:5432/Jagueraha";
    private static final String DB_USER = "postgres";
    private static final String DB_PASS = "admin";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Connection conn = null;

        try {
            // Conexión a PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            // Ruta del archivo .jasper (dentro de resources/reports)
            InputStream reporteStream = getServletContext().getResourceAsStream("/WEB-INF/classes/reports/Mantenimientos.jasper");

            if (reporteStream == null) {
                throw new ServletException("No se encontró el archivo del reporte Mantenimientos.jasper");
            }

            // Cargar el reporte
            JasperReport jasperReport = (JasperReport) JRLoader.loadObject(reporteStream);

            // Llenar el reporte
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, null, conn);

            // Configurar respuesta como PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=Mantenimientos.pdf");

            // Exportar a PDF
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Error en la conexión a la base de datos: " + e.getMessage(), e);
        } catch (JRException e) {
            throw new ServletException("Error generando el reporte Mantenimientos", e);
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }
}
    