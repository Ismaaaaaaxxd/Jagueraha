<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, java.text.NumberFormat, java.util.Locale, java.text.SimpleDateFormat" %>
<%@include file="../conexion/Conexion.jsp" %>
<%    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;

    String tipo = request.getParameter("campo");
    String pk = request.getParameter("pk");

    try {
        if (conn == null) {
            out.print("error_bd: No se pudo conectar a la base de datos.");
            return;
        }

        switch (tipo) {
            case "guardar":
            case "modificar":
                // Validación de campos del lado del servidor
                if (request.getParameter("idVehiculo") == null || request.getParameter("idVehiculo").isEmpty()
                        || request.getParameter("fechaMantenimiento") == null || request.getParameter("fechaMantenimiento").isEmpty()
                        || request.getParameter("kilometraje") == null || request.getParameter("kilometraje").isEmpty()
                        || request.getParameter("tipoMantenimiento") == null || request.getParameter("tipoMantenimiento").isEmpty()
                        || request.getParameter("costo") == null || request.getParameter("costo").isEmpty()) {
                    out.print("campos_vacios");
                    break;
                }

                String sql = "";
                if ("guardar".equals(tipo)) {
                    sql = "INSERT INTO mantenimientos(id_vehiculo, fecha_mantenimiento, kilometraje, tipo_mantenimiento, costo, taller_responsable) VALUES(?, ?, ?, ?, ?, ?)";
                } else {
                    sql = "UPDATE mantenimientos SET id_vehiculo=?, fecha_mantenimiento=?, kilometraje=?, tipo_mantenimiento=?, costo=?, taller_responsable=? WHERE id_mantenimiento=?";
                }

                ps = conn.prepareStatement(sql);
                ps.setInt(1, Integer.parseInt(request.getParameter("idVehiculo")));
                ps.setDate(2, java.sql.Date.valueOf(request.getParameter("fechaMantenimiento")));
                ps.setInt(3, Integer.parseInt(request.getParameter("kilometraje")));
                ps.setString(4, request.getParameter("tipoMantenimiento"));
                ps.setDouble(5, Double.parseDouble(request.getParameter("costo")));
                ps.setString(6, request.getParameter("tallerResponsable"));
                if ("modificar".equals(tipo)) {
                    ps.setInt(7, Integer.parseInt(pk));
                }

                ps.executeUpdate();
                out.print("exito");
                break;

            case "listar":
                sql = "SELECT m.id_mantenimiento, m.id_vehiculo, m.fecha_mantenimiento, m.kilometraje, m.tipo_mantenimiento, m.costo, m.taller_responsable, v.descripcion as vehiculo_desc, v.chapa as vehiculo_chapa FROM mantenimientos m JOIN vehiculos v ON m.id_vehiculo = v.id ORDER BY m.fecha_mantenimiento DESC, m.id_mantenimiento DESC";
                ps = conn.prepareStatement(sql);
                rs = ps.executeQuery();

                NumberFormat costoFormatter = NumberFormat.getCurrencyInstance(new Locale("es", "PY"));
                costoFormatter.setMinimumFractionDigits(0);
                costoFormatter.setMaximumFractionDigits(0);
                NumberFormat kmFormatter = NumberFormat.getNumberInstance(new Locale("es", "PY"));

                while (rs.next()) {
                    String tallerHtml = rs.getString("taller_responsable") != null ? rs.getString("taller_responsable").replace("'", "\\'") : "";
%>
<tr>
    <td><%= rs.getInt("id_mantenimiento")%></td>
    <td><%= rs.getString("vehiculo_desc") + " (" + rs.getString("vehiculo_chapa") + ")"%></td>
    <td><%= new SimpleDateFormat("dd/MM/yyyy").format(rs.getDate("fecha_mantenimiento"))%></td>
    <td><%= kmFormatter.format(rs.getInt("kilometraje"))%> km</td>
    <td><%= rs.getString("tipo_mantenimiento")%></td>
    <td><%= costoFormatter.format(rs.getDouble("costo"))%></td>
    <td>
        <a style="cursor: pointer" onclick="datosModif('<%= rs.getInt("id_mantenimiento")%>', '<%= rs.getInt("id_vehiculo")%>', '<%= rs.getDate("fecha_mantenimiento")%>', '<%= rs.getInt("kilometraje")%>', '<%= rs.getString("tipo_mantenimiento").replace("'", "\\'")%>', '<%= rs.getDouble("costo")%>', '<%= tallerHtml%>')">
            <i class="fas fa-edit" style="color:green"></i>
        </a>
        <a style="cursor: pointer" onclick="dell('<%= rs.getInt("id_mantenimiento")%>')">
            <i class="fas fa-trash-alt" style="color:red"></i>
        </a>
        <a href="${pageContext.request.contextPath}/reporteMantenimientoPorId?id=<%= rs.getString("id_mantenimiento")%>" target="_blank" class="nav-icon bi bi-printer" title="Imprimir"></a>
    </td>
</tr>
<%
        }
        break;

    case "eliminar":
        sql = "DELETE FROM mantenimientos WHERE id_mantenimiento = ?";
        ps = conn.prepareStatement(sql);
        ps.setInt(1, Integer.parseInt(pk));
        int rowsAffected = ps.executeUpdate();
        if (rowsAffected > 0) {
            out.print("exito");
        } else {
            out.print("no_encontrado");
        }
        break;

    case "listarVehiculos":
        ps = conn.prepareStatement("SELECT id, descripcion, chapa FROM vehiculos ORDER BY descripcion ASC");
        rs = ps.executeQuery();
        while (rs.next()) {
%>
<option value="<%= rs.getInt("id")%>"><%= rs.getString("descripcion") + " (" + rs.getString("chapa") + ")"%></option>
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