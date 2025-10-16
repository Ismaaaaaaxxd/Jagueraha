<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.Statement"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.sql.Timestamp"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.net.URLEncoder" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>
<%    // Configurar la respuesta para evitar caché y asegurar UTF-8
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    Statement st = null;
    ResultSet rs = null;
    PreparedStatement ps = null;

    String tipo = request.getParameter("campo");
    String nombre = request.getParameter("nombre");
    String usuario = request.getParameter("usuario");
    String contra = request.getParameter("contra");
    String rolIdStr = request.getParameter("rol");
    String pk = request.getParameter("pk");

    // Limpiar espacios en blanco
    if (nombre != null) {
        nombre = nombre.trim();
    }
    if (usuario != null) {
        usuario = usuario.trim();
    }
    if (contra != null) {
        contra = contra.trim();
    }

    Integer rolId = null;
    if (rolIdStr != null && !rolIdStr.isEmpty()) {
        try {
            rolId = Integer.parseInt(rolIdStr);
        } catch (NumberFormatException e) {
            out.print("error_validacion: ID de rol inválido.");
            return;
        }
    }

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo establecer conexión a la base de datos.");
            return;
        }

        if (tipo == null || tipo.isEmpty()) {
            out.print("error: Tipo de operación no especificado.");
            return;
        }

        switch (tipo) {
            case "guardar":
                if (nombre == null || nombre.isEmpty() || usuario == null || usuario.isEmpty()
                        || contra == null || contra.isEmpty() || rolId == null) {
                    out.print("error_validacion: Todos los campos son obligatorios (nombre, usuario, contraseña, rol).");
                    return;
                }

                // Verificar si el usuario ya existe
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Usuarios WHERE LOWER(usuario) = LOWER(?)");
                ps.setString(1, usuario);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("usuario_existe");
                    return;
                }

                // Verificar si el nombre ya existe
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Usuarios WHERE LOWER(nombre) = LOWER(?)");
                ps.setString(1, nombre);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("nombre_existe");
                    return;
                }

                String insertSql = "INSERT INTO Usuarios(nombre, usuario, contrasena, rol) VALUES(?, ?, ?, ?)";
                ps = conn.prepareStatement(insertSql);
                ps.setString(1, nombre);
                ps.setString(2, usuario);
                ps.setString(3, contra); // En un sistema real, la contraseña debería ser hasheada
                ps.setInt(4, rolId);
                ps.executeUpdate();
                out.print("exito");
                break;

            case "listar":
                String listSql = "SELECT u.id, u.nombre, u.usuario, u.fecha_registro, p.rol as nombre_rol, p.id as id_rol "
                        + "FROM Usuarios u JOIN puesto p ON u.rol = p.id ORDER BY u.id DESC";
                st = conn.createStatement();
                rs = st.executeQuery(listSql);
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
                while (rs.next()) {
                    int id = rs.getInt("id");
                    String nom = rs.getString("nombre");
                    String user = rs.getString("usuario");
                    String nombreRol = rs.getString("nombre_rol");
                    int idRol = rs.getInt("id_rol");
                    Timestamp fechaCreacion = rs.getTimestamp("fecha_registro");
                    String fechaFormateada = (fechaCreacion != null) ? sdf.format(fechaCreacion) : "";
%>
<tr>
    <td><%= id%></td>
    <td><%= nom%></td>
    <td><%= user%></td>
    <td><%= nombreRol%></td>
    <td><%= fechaFormateada%></td>
    <td>
        <a style="cursor: pointer" onclick="datosModif('<%= id%>', '<%= nom%>', '<%= user%>', '<%= idRol%>')" 
           data-toggle="modal" data-target="#exampleModal">
            <i class="fas fa-edit" style="color:green"></i>
        </a>
        <a style="cursor: pointer" onclick="dell(<%= id%>)">
            <i class="fas fa-trash-alt" style="color:red"></i>
        </a>
        <a href="${pageContext.request.contextPath}/reporteUsuariosPorId?id=<%= rs.getString("id")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
    </td>
</tr>
<%
                }
                break;

            case "modificar":
                if (pk == null || pk.isEmpty() || nombre == null || nombre.isEmpty()
                        || usuario == null || usuario.isEmpty() || rolId == null) {
                    out.print("error_validacion: Los campos nombre, usuario y rol son obligatorios para modificar.");
                    return;
                }

                int userId = Integer.parseInt(pk);

                // Verificar duplicados excluyendo al usuario actual
                ps = conn.prepareStatement("SELECT COUNT(*) FROM Usuarios WHERE LOWER(usuario) = LOWER(?) AND id <> ?");
                ps.setString(1, usuario);
                ps.setInt(2, userId);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("usuario_existe");
                    return;
                }

                ps = conn.prepareStatement("SELECT COUNT(*) FROM Usuarios WHERE LOWER(nombre) = LOWER(?) AND id <> ?");
                ps.setString(1, nombre);
                ps.setInt(2, userId);
                rs = ps.executeQuery();
                if (rs.next() && rs.getInt(1) > 0) {
                    out.print("nombre_existe");
                    return;
                }

                // Lógica para actualizar contraseña solo si se proporciona una nueva
                if (contra != null && !contra.isEmpty()) {
                    // Actualizar todos los campos, incluida la contraseña
                    String updateSql = "UPDATE Usuarios SET nombre=?, usuario=?, contrasena=?, rol=? WHERE id=?";
                    ps = conn.prepareStatement(updateSql);
                    ps.setString(1, nombre);
                    ps.setString(2, usuario);
                    ps.setString(3, contra); // Guardar nueva contraseña
                    ps.setInt(4, rolId);
                    ps.setInt(5, userId);
                } else {
                    // Actualizar sin cambiar la contraseña
                    String updateSql = "UPDATE Usuarios SET nombre=?, usuario=?, rol=? WHERE id=?";
                    ps = conn.prepareStatement(updateSql);
                    ps.setString(1, nombre);
                    ps.setString(2, usuario);
                    ps.setInt(3, rolId);
                    ps.setInt(4, userId);
                }
                ps.executeUpdate();
                out.print("exito");
                break;

            case "eliminar":
                if (pk == null || pk.isEmpty()) {
                    out.print("error: ID de usuario no especificado.");
                    return;
                }
                String deleteSql = "DELETE FROM Usuarios WHERE id=?";
                ps = conn.prepareStatement(deleteSql);
                ps.setInt(1, Integer.parseInt(pk));
                int rowsAffected = ps.executeUpdate();
                if (rowsAffected > 0) {
                    out.print("exito");
                } else {
                    out.print("no_encontrado");
                }
                break;

            case "listarRoles":
                String sqlRoles = "SELECT id, rol FROM puesto ORDER BY rol ASC";
                ps = conn.prepareStatement(sqlRoles);
                rs = ps.executeQuery();
                while (rs.next()) {
                    out.print("<option value='" + rs.getInt("id") + "'>" + rs.getString("rol") + "</option>");
                }
                break;

            default:
                out.print("error: tipo de operación no reconocido");
                break;
        }
    } catch (SQLException e) {
        e.printStackTrace();
        out.print("error_bd: " + e.getMessage());
    } catch (Exception e) {
        e.printStackTrace();
        out.print("error_inesperado: " + e.getMessage());
    } finally {
        if (rs != null) try {
            rs.close();
        } catch (SQLException ignore) {
        }
        if (st != null) try {
            st.close();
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