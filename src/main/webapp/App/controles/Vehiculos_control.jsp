<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.Statement" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;

    String tipo = request.getParameter("campo") != null ? request.getParameter("campo").trim() : "";
    String pk = request.getParameter("pk") != null ? request.getParameter("pk").trim() : "";
    String descripcion = request.getParameter("descripcion") != null ? request.getParameter("descripcion").trim() : "";
    String color = request.getParameter("color") != null ? request.getParameter("color").trim() : "";
    String chapa = request.getParameter("chapa") != null ? request.getParameter("chapa").trim() : "";
    String capacidadStr = request.getParameter("capacidad") != null ? request.getParameter("capacidad").trim() : "";
    String id_modeloStr = request.getParameter("id_modelo") != null ? request.getParameter("id_modelo").trim() : "";
    String id_marcaStr = request.getParameter("id_marca") != null ? request.getParameter("id_marca").trim() : "";

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo conectar a la base de datos.");
            return;
        }

        switch (tipo) {
            case "guardar":
            case "modificar":
                if (descripcion.isEmpty() || color.isEmpty() || chapa.isEmpty() || capacidadStr.isEmpty() || id_modeloStr.isEmpty() || id_marcaStr.isEmpty()) {
                    out.print("campos_vacios");
                    break;
                }

                // Chequeo de duplicado de chapa
                if (tipo.equals("guardar")) {
                    ps = conn.prepareStatement("SELECT COUNT(*) FROM Vehiculos WHERE LOWER(chapa) = LOWER(?)");
                    ps.setString(1, chapa);
                } else {
                    ps = conn.prepareStatement("SELECT COUNT(*) FROM Vehiculos WHERE LOWER(chapa) = LOWER(?) AND id <> ?");
                    ps.setString(1, chapa);
                    ps.setInt(2, Integer.parseInt(pk));
                }
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("chapa_existe");
                    break;
                }
                rs.close();
                ps.close();

                // Operación de inserción o actualización
                if (tipo.equals("guardar")) {
                    ps = conn.prepareStatement("INSERT INTO Vehiculos(descripcion, color, chapa, capacidad_litros, id_modelo, id_marca) VALUES(?, ?, ?, ?, ?, ?)");
                } else {
                    ps = conn.prepareStatement("UPDATE Vehiculos SET descripcion=?, color=?, chapa=?, capacidad_litros=?, id_modelo=?, id_marca=? WHERE id=?");
                }
                ps.setString(1, descripcion);
                ps.setString(2, color);
                ps.setString(3, chapa);
                ps.setDouble(4, Double.parseDouble(capacidadStr));
                ps.setInt(5, Integer.parseInt(id_modeloStr));
                ps.setInt(6, Integer.parseInt(id_marcaStr));
                if (tipo.equals("modificar")) {
                    ps.setInt(7, Integer.parseInt(pk));
                }
                ps.executeUpdate();
                out.print("exito");
                break;

            case "listar":
                ps = conn.prepareStatement("SELECT v.id, ma.nombre AS marca_nombre, mo.nombre AS modelo_nombre, v.descripcion, v.color, v.chapa, v.capacidad_litros, ma.id as marca_id, mo.id as modelo_id FROM Vehiculos v JOIN Modelos mo ON v.id_modelo = mo.id JOIN Marcas ma ON v.id_marca = ma.id ORDER BY v.id DESC");
                rs = ps.executeQuery();
                while (rs.next()) {
        %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("marca_nombre") %></td>
                <td><%= rs.getString("modelo_nombre") %></td>
                <td><%= rs.getString("descripcion") %></td>
                <td><%= rs.getString("color") %></td>
                <td><%= rs.getString("chapa") %></td>
                <td><%= rs.getDouble("capacidad_litros") %> L</td>
                <td>
                    <a style="cursor: pointer" onclick="datosModif('<%= rs.getInt("id")%>','<%= rs.getInt("marca_id")%>','<%= rs.getInt("modelo_id")%>','<%= rs.getString("descripcion").replace("'", "\\'")%>','<%= rs.getString("color").replace("'", "\\'")%>','<%= rs.getString("chapa").replace("'", "\\'")%>','<%= rs.getDouble("capacidad_litros")%>')"><i class="fas fa-edit" style="color:green"></i></a>
                    <a style="cursor: pointer" onclick="dell(<%= rs.getInt("id")%>)"><i class="fas fa-trash-alt" style="color:red"></i></a>
                     <a href="${pageContext.request.contextPath}/reporteVehiculoPorId?id=<%= rs.getString("id")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
                </td>
            </tr>
        <%
                }
                break;

            case "eliminar":
                // ===== MEJORA DE LÓGICA: VERIFICAR DEPENDENCIAS ANTES DE ELIMINAR =====
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Mantenimientos WHERE id_vehiculo = ?");
                ps.setInt(1, Integer.parseInt(pk));
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("vehiculo_con_mantenimiento");
                    break;
                }
                rs.close();
                ps.close();
                // Si no hay dependencias, proceder a eliminar
                ps = conn.prepareStatement("DELETE FROM Vehiculos WHERE id = ?");
                ps.setInt(1, Integer.parseInt(pk));
                int rowsAffected = ps.executeUpdate();
                if (rowsAffected > 0) {
                    out.print("exito");
                } else {
                    out.print("no_encontrado");
                }
                break;

            case "listarMarcas":
                ps = conn.prepareStatement("SELECT id, nombre FROM Marcas ORDER BY nombre ASC");
                rs = ps.executeQuery();
                while (rs.next()) {
        %>
            <option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
        <%
                }
                break;

            case "listarModelos":
                if (id_marcaStr != null && !id_marcaStr.isEmpty()) {
                    ps = conn.prepareStatement("SELECT id, nombre FROM Modelos WHERE id_marca = ? ORDER BY nombre ASC");
                    ps.setInt(1, Integer.parseInt(id_marcaStr));
                    rs = ps.executeQuery();
                    while (rs.next()) {
        %>
            <option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
        <%
                    }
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