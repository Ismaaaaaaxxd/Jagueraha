<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.Statement" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>
<%
    // Configuración para evitar caché y asegurar UTF-8
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;

    String tipo = request.getParameter("campo");
    String nombre = request.getParameter("nombre");
    String puerta = request.getParameter("puerta");
    String plaza = request.getParameter("plaza");
    String pk = request.getParameter("pk");
    String marcaId = request.getParameter("marca");

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo conectar a la base de datos.");
            return;
        }
        if (tipo == null || tipo.trim().isEmpty()) {
            out.print("error: Tipo de operación no especificado.");
            return;
        }

        switch (tipo) {
            case "guardar":
                // Validación de campos vacíos
                if (nombre == null || nombre.trim().isEmpty() || puerta == null || puerta.trim().isEmpty() || plaza == null || plaza.trim().isEmpty() || marcaId == null || marcaId.trim().isEmpty()) {
                    out.print("campos_vacios");
                    break;
                }

                // Chequeo de duplicados usando PreparedStatement
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Modelos WHERE LOWER(nombre) = LOWER(?) AND id_marca = ?");
                ps.setString(1, nombre.trim());
                ps.setInt(2, Integer.parseInt(marcaId));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("modelo_existe");
                } else {
                    ps.close(); // Cerrar el PreparedStatement anterior
                    ps = conn.prepareStatement("INSERT INTO Modelos(nombre, num_puertas, num_plazas, id_marca) VALUES(?, ?, ?, ?)");
                    ps.setString(1, nombre.trim());
                    ps.setInt(2, Integer.parseInt(puerta.trim()));
                    ps.setInt(3, Integer.parseInt(plaza.trim()));
                    ps.setInt(4, Integer.parseInt(marcaId));
                    ps.executeUpdate();
                    out.print("exito");
                }
                break;

            case "modificar":
                if (pk == null || pk.trim().isEmpty() || nombre == null || nombre.trim().isEmpty() || puerta == null || puerta.trim().isEmpty() || plaza == null || plaza.trim().isEmpty() || marcaId == null || marcaId.trim().isEmpty()) {
                    out.print("campos_vacios");
                    break;
                }

                // Chequeo de duplicados al modificar, excluyendo el registro actual
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Modelos WHERE LOWER(nombre) = LOWER(?) AND id_marca = ? AND id <> ?");
                ps.setString(1, nombre.trim());
                ps.setInt(2, Integer.parseInt(marcaId));
                ps.setInt(3, Integer.parseInt(pk));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("modelo_existe");
                } else {
                    ps.close();
                    ps = conn.prepareStatement("UPDATE Modelos SET nombre=?, num_puertas=?, num_plazas=?, id_marca=? WHERE id=?");
                    ps.setString(1, nombre.trim());
                    ps.setInt(2, Integer.parseInt(puerta.trim()));
                    ps.setInt(3, Integer.parseInt(plaza.trim()));
                    ps.setInt(4, Integer.parseInt(marcaId));
                    ps.setInt(5, Integer.parseInt(pk));
                    ps.executeUpdate();
                    out.print("exito");
                }
                break;

            case "listar":
                ps = conn.prepareStatement("SELECT m.id, m.nombre, m.num_puertas, m.num_plazas, ma.nombre as nombre_marca, ma.id as id_marca FROM Modelos m JOIN Marcas ma ON m.id_marca = ma.id ORDER BY m.id DESC");
                rs = ps.executeQuery();
                while (rs.next()) {
        %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("nombre") %></td>
                <td><%= rs.getInt("num_puertas") %></td>
                <td><%= rs.getInt("num_plazas") %></td>
                <td><%= rs.getString("nombre_marca") %></td>
                <td>
                    <a style="cursor: pointer" onclick="datosModif('<%= rs.getInt("id")%>', '<%= rs.getString("nombre")%>', '<%= rs.getInt("num_puertas")%>', '<%= rs.getInt("num_plazas")%>', '<%= rs.getInt("id_marca")%>')"><i class="fas fa-edit" style="color:green"></i></a>
                    <a style="cursor: pointer" onclick="dell(<%= rs.getInt("id")%>)"><i class="fas fa-trash-alt" style="color:red"></i></a>
                    <a href="${pageContext.request.contextPath}/reporteModeloPorId?id=<%= rs.getString("id")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
                </td>
            </tr>
        <%
                }
                break;

            case "eliminar":
                if (pk == null || pk.trim().isEmpty()) {
                    out.print("error_id");
                    break;
                }
                // NUEVA VALIDACIÓN: Verificar si el modelo está en uso en la tabla Vehiculos
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Vehiculos WHERE id_modelo = ?");
                ps.setInt(1, Integer.parseInt(pk));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("modelo_con_vehiculos");
                } else {
                    ps.close();
                    ps = conn.prepareStatement("DELETE FROM Modelos WHERE id = ?");
                    ps.setInt(1, Integer.parseInt(pk));
                    int rowsAffected = ps.executeUpdate();
                    if (rowsAffected > 0) {
                        out.print("exito");
                    } else {
                        out.print("no_encontrado");
                    }
                }
                break;

            case "listarMarcas":
                ps = conn.prepareStatement("SELECT id, nombre FROM Marcas ORDER BY nombre ASC");
                rs = ps.executeQuery();
                while (rs.next()) {
        %>
            <option value="<%= rs.getInt("id")%>"><%= rs.getString("nombre")%></option>
        <%
                }
                break;

            default:
                out.print("operacion_no_reconocida");
                break;
        }

    } catch (Exception e) {
        e.printStackTrace();
        out.print("error_bd: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
        if (ps != null) try { ps.close(); } catch (SQLException ignore) {}
        if (conn != null) try { conn.close(); } catch (SQLException ignore) {}
    }
%>