<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="jakarta.servlet.http.HttpServletResponse"%>
<%@page import="java.net.URLEncoder" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;

    String tipo = request.getParameter("campo");
    String pk = request.getParameter("pk");
    String nombre = request.getParameter("nombreCombustible");
    String precioLitroStr = request.getParameter("precioLitro");
    if (nombre != null) {
        nombre = nombre.trim();
    }

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo conectar a la base de datos.");
            return;
        }
        if (tipo == null || tipo.isEmpty()) {
            out.print("operacion_no_especificada");
            return;
        }

        switch (tipo) {
            case "guardar":
                ps = conn.prepareStatement("SELECT COUNT(*) FROM combustibles WHERE LOWER(nombre) = LOWER(?)");
                ps.setString(1, nombre);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("nombre_existe");
                    break;
                }
                rs.close();
                ps.close();

                ps = conn.prepareStatement("INSERT INTO combustibles(nombre, precio_litro) VALUES(?, ?)");
                ps.setString(1, nombre);
                ps.setDouble(2, Double.parseDouble(precioLitroStr));
                ps.executeUpdate();
                out.print("exito");
                break;

            case "modificar":
                ps = conn.prepareStatement("SELECT COUNT(*) FROM combustibles WHERE LOWER(nombre) = LOWER(?) AND id_combustible <> ?");
                ps.setString(1, nombre);
                ps.setInt(2, Integer.parseInt(pk));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("nombre_existe");
                    break;
                }
                rs.close();
                ps.close();

                ps = conn.prepareStatement("UPDATE combustibles SET nombre=?, precio_litro=? WHERE id_combustible=?");
                ps.setString(1, nombre);
                ps.setDouble(2, Double.parseDouble(precioLitroStr));
                ps.setInt(3, Integer.parseInt(pk));
                ps.executeUpdate();
                out.print("exito");
                break;

            case "listar":
                ps = conn.prepareStatement("SELECT id_combustible, nombre, precio_litro FROM combustibles ORDER BY nombre ASC");
                rs = ps.executeQuery();
                while (rs.next()) {
                    String dbNombre = rs.getString("nombre");
%>
<tr>
    <td><%= rs.getInt("id_combustible")%></td>
    <td><%= dbNombre%></td>
    <td><%= String.format(java.util.Locale.GERMANY, "%,.0f", rs.getDouble("precio_litro"))%></td>
    <td>
        <a style="cursor: pointer" onclick="datosModif('<%= rs.getInt("id_combustible")%>', '<%= URLEncoder.encode(dbNombre, "UTF-8")%>', '<%= rs.getDouble("precio_litro")%>')">
            <i class="fas fa-edit" style="color:green"></i>
        </a>
        <a style="cursor: pointer" onclick="dell(<%= rs.getInt("id_combustible")%>)">
            <i class="fas fa-trash-alt" style="color:red"></i>
        </a>
        <a href="${pageContext.request.contextPath}/reporteCombustiblePorId?id=<%= rs.getString("id_combustible")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
    </td>
</tr>
<%
                }
                break;

            case "eliminar":

                // Si no está en uso, procede a eliminarlo.
                ps = conn.prepareStatement("DELETE FROM combustibles WHERE id_combustible = ?");
                ps.setInt(1, Integer.parseInt(pk));
                int rowsAffected = ps.executeUpdate();
                if (rowsAffected > 0) {
                    out.print("exito");
                } else {
                    out.print("no_encontrado");
                }
                break;
                
            default:
                out.print("operacion_no_reconocida");
                break;
        }
    } catch (NumberFormatException e) {
        e.printStackTrace();
        out.print("error_formato_precio");
    } catch (SQLException e) {
        e.printStackTrace();
        out.print("error_bd: " + e.getMessage());
    } finally {
        if (rs != null) try {
            rs.close();
        } catch (SQLException ignore) {
        }
        if (ps != null) try {
            ps.close();
        } catch (SQLException ignore) {
        }
        if (conn != null) try {
            conn.close();
        } catch (SQLException ignore) {
        }
    }
%>