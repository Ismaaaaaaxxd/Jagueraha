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
import net.sf.jasperreports.engine.util.JRLoader;

@WebServlet(name = "reporteModelo", urlPatterns = {"/reporteModelo"})
public class reporteModelo extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Configuración de la base de datos
    private static final String DB_URL = "jdbc:postgresql://localhost:5432/Jagueraha";
    private static final String DB_USER = "postgres";
    private static final String DB_PASS = "admin";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        Connection conn = null;

        try {
            // Cargar driver de PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            

            // Ruta del archivo .jasper (compilado desde el JRXML de Modelos)
            InputStream reporteStream = getServletContext().getResourceAsStream("/WEB-INF/classes/reports/Modelos.jasper");

            if (reporteStream == null) {
                throw new ServletException("No se encontró el archivo del reporte Modelos.jasper");
            }

            // Cargar el reporte
            JasperReport jasperReport = (JasperReport) JRLoader.loadObject(reporteStream);

            // Llenar el reporte (sin parámetros)
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, new HashMap<>(), conn);

            // Configurar respuesta como PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=Modelos.pdf");

            // Exportar a PDF
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Error en la conexión a la base de datos: " + e.getMessage(), e);
        } catch (JRException e) {
            throw new ServletException("Error generando el reporte Modelos", e);
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }
}
