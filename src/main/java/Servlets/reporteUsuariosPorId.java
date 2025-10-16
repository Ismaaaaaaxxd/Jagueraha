/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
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

@WebServlet(name = "reporteUsuariosPorId", urlPatterns = {"/reporteUsuariosPorId"})
public class reporteUsuariosPorId extends HttpServlet {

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
            // Obtener el parámetro desde la URL (?id=1)
            String idParam = request.getParameter("id");
            if (idParam == null) {
                throw new ServletException("Debe enviar el parámetro 'id'");
            }
            int idUsuario = Integer.parseInt(idParam);

            // Conexión a PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            // Ruta del archivo .jasper
            InputStream reporteStream = getServletContext()
                    .getResourceAsStream("/WEB-INF/classes/reports/usuarios_id.jasper");

            if (reporteStream == null) {
                throw new ServletException("No se encontró el archivo del reporte Usuario_id.jasper");
            }

            // Cargar el reporte
            JasperReport jasperReport = (JasperReport) JRLoader.loadObject(reporteStream);

            // Parámetros
            HashMap<String, Object> params = new HashMap<>();
            params.put("usuarioId", idUsuario);


            // Llenar el reporte
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, params, conn);

            // Configurar respuesta como PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=Usuario_" + idUsuario + ".pdf");

            // Exportar a PDF
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (ClassNotFoundException | SQLException e) {
            throw new ServletException("Error en la conexión a la base de datos: " + e.getMessage(), e);
        } catch (JRException e) {
            throw new ServletException("Error generando el reporte UsuarioPorId", e);
        } catch (NumberFormatException e) {
            throw new ServletException("El parámetro 'id' debe ser un número válido.", e);
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }
}
