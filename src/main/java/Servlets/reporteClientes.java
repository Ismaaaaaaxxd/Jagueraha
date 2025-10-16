package Servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import net.sf.jasperreports.engine.*;
import net.sf.jasperreports.engine.util.JRLoader;

import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.DriverManager;

@WebServlet(name = "reporteClientes", urlPatterns = {"/reporteClientes"})
public class reporteClientes extends HttpServlet {

   private static final String DB_URL = "jdbc:postgresql://localhost:5432/Jagueraha";
    private static final String DB_USER = "postgres";
    private static final String DB_PASS = "admin";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        Connection conn = null;
        try {
            // 1. Conectar a PostgreSQL
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            // 2. Localizar el reporte dentro de resources
            String path = getServletContext().getRealPath("/WEB-INF/classes/reports/Clientes.jasper");
            JasperReport reporte = (JasperReport) JRLoader.loadObjectFromFile(path);

            // 3. Llenar el reporte (null si no hay parámetros)
            JasperPrint jasperPrint = JasperFillManager.fillReport(reporte, null, conn);

            // 4. Configurar la respuesta como PDF
            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition", "inline; filename=clientes.pdf");

            // 5. Exportar a PDF
            OutputStream out = resp.getOutputStream();
            JasperExportManager.exportReportToPdfStream(jasperPrint, out);

            out.flush();
            out.close();

        } catch (Exception e) {
            throw new ServletException("Error generando el reporte Clientes", e);
        } finally {
            try {
                if (conn != null) conn.close();
            } catch (Exception ignored) {}
        }
    }
    
}
