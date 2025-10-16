<%-- File: ../controles/Control_remisiones.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.Statement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>
<%@page import="java.io.BufferedReader" %>
<%@page import="java.io.InputStreamReader" %>
<%@page import="java.util.List" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.sql.Date" %>
<%@page import="java.net.URLEncoder" %>
<%@page import="java.net.URLDecoder" %>
<%@page import="java.text.DecimalFormat" %>
<%@page import="java.sql.ResultSetMetaData" %>
<%@page import="jakarta.json.Json" %>
<%@page import="jakarta.json.JsonObjectBuilder" %>
<%@page import="jakarta.json.JsonObject" %>


<%!
    // Función para obtener el estado de una remisión
    private String obtenerEstadoRemision(int idRemision, Connection conn) throws SQLException {
        PreparedStatement ps = null;
        ResultSet rs = null;
        String estado = null;
        try {
            String sql = "SELECT estado_remision FROM remisiones WHERE id_remision = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idRemision);
            rs = ps.executeQuery();
            if (rs.next()) {
                estado = rs.getString("estado_remision");
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { System.err.println("Error closing ResultSet in obtenerEstadoRemision: " + e.getMessage()); }
            if (ps != null) try { ps.close(); } catch (SQLException e) { System.err.println("Error closing PreparedStatement in obtenerEstadoRemision: " + e.getMessage()); }
        }
        return estado;
    }

    // Función para contar los detalles de una remisión
    private int contarDetallesRemision(int idRemision, Connection conn) throws SQLException {
        PreparedStatement ps = null;
        ResultSet rs = null;
        int count = 0;
        try {
            String sql = "SELECT COUNT(*) FROM detalle_remision WHERE id_remision = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idRemision);
            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) { System.err.println("Error closing ResultSet in contarDetallesRemision: " + e.getMessage()); }
            if (ps != null) try { ps.close(); } catch (SQLException e) { System.err.println("Error closing PreparedStatement in contarDetallesRemision: " + e.getMessage()); }
        }
        return count;
    }
%>

<%
    // Set headers to prevent caching
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    response.setContentType("text/plain;charset=UTF-8");

    PreparedStatement ps = null;
    ResultSet rs = null;
    String tipo = request.getParameter("campo");
    String tipoDetalle = request.getParameter("campoDetalle");
    int idUsuarioLogueado = (session.getAttribute("idUsuarioLogueado") != null) ? (Integer) session.getAttribute("idUsuarioLogueado") : 0;
    try {
        if (conn == null) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("error_bd: Error de conexión a la base de datos.");
            return;
        }

        // List support data (clientes, vehiculos, etc.)
        if ("listarClientes".equals(tipo)) {
            ps = conn.prepareStatement("SELECT id_cliente, nombre_empresa FROM cliente ORDER BY nombre_empresa");
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + rs.getInt("id_cliente") + "'>" + rs.getString("nombre_empresa") + "</option>");
            }
            return;
        } else if ("listarVehiculos".equals(tipo)) {
            ps = conn.prepareStatement("SELECT id, chapa FROM vehiculos ORDER BY chapa");
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + rs.getInt("id") + "'>" + rs.getString("chapa") + "</option>");
            }
            return;
        } else if ("listarPersonales".equals(tipo)) {
            ps = conn.prepareStatement("SELECT id, Nombre_completo FROM Personales ORDER BY Nombre_completo");
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + rs.getInt("id") + "'>" + rs.getString("Nombre_completo") + "</option>");
            }
            return;
        } else if ("listarCombustibles".equals(tipo)) {
            ps = conn.prepareStatement("SELECT nombre FROM combustibles ORDER BY nombre");
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + URLEncoder.encode(rs.getString("nombre"), "UTF-8") + "'>" + rs.getString("nombre") + "</option>");
            }
            return;
        } else if ("obtenerPrecioCombustible".equals(tipo)) {
            String nombreCombustible = URLDecoder.decode(request.getParameter("nombre_combustible"), "UTF-8");
            ps = conn.prepareStatement("SELECT precio_litro FROM combustibles WHERE nombre = ?");
            ps.setString(1, nombreCombustible);
            rs = ps.executeQuery();
            out.print(rs.next() ? rs.getDouble("precio_litro") : "0.00");
            return;
        } else if ("obtenerRemisionPorId".equals(tipo)) {
            int id_remision = Integer.parseInt(request.getParameter("id_remision"));
            ps = conn.prepareStatement("SELECT * FROM remisiones WHERE id_remision = ?");
            ps.setInt(1, id_remision);
            rs = ps.executeQuery();
            if (rs.next()) {
                JsonObjectBuilder jsonBuilder = Json.createObjectBuilder()
                        .add("id_remision", rs.getInt("id_remision"))
                        .add("numero_remision", rs.getString("numero_remision"))
                        .add("fecha_remision", rs.getDate("fecha_remision").toString())
    
                        .add("fecha_entrega", (rs.getDate("fecha_entrega") != null) ? rs.getDate("fecha_entrega").toString() : "null")
                        .add("id_cliente", rs.getInt("id_cliente"));
                if (rs.getObject("id_vehiculo") != null) jsonBuilder.add("id_vehiculo", rs.getInt("id_vehiculo")); else jsonBuilder.addNull("id_vehiculo");
                if (rs.getObject("id_personal") != null) jsonBuilder.add("id_personal", rs.getInt("id_personal")); else jsonBuilder.addNull("id_personal");
                jsonBuilder.add("estado_remision", rs.getString("estado_remision")).add("id_usuario", rs.getInt("id_usuario"));
                out.print(jsonBuilder.build().toString());
            } else {
                out.print("no_encontrado");
            }
            return;
        }

        String operationType = (tipoDetalle != null) ? tipoDetalle : tipo;
        if (operationType == null) {
            out.print("error_operacion: Operación no especificada (campo o campoDetalle es nulo).");
            return;
        }

        switch (operationType) {
            case "obtenerOCrearPendiente":
                conn.setAutoCommit(false); // Iniciar transacción
                try {
                    // 1. Buscar una remisión 'Pendiente' existente para el usuario logueado
                    ps = conn.prepareStatement("SELECT id_remision FROM remisiones WHERE estado_remision = 'Pendiente' AND id_usuario = ?");
                    ps.setInt(1, idUsuarioLogueado);
                    rs = ps.executeQuery();

                    if (rs.next()) {
                        // 2. Si se encuentra, devolver el ID de la remisión existente
                        conn.commit(); // No se hicieron cambios, pero es buena práctica.
                        out.print("exito_encontrado:" + rs.getInt("id_remision"));
                    } else {
                        // 3. Si no se encuentra, crear una nueva remisión 'Pendiente'
                        rs.close(); // Cerrar el resultset anterior
                        ps.close(); // Cerrar el statement anterior

                        // Lógica para obtener el siguiente número de remisión
                        ps = conn.prepareStatement("SELECT MAX(CAST(numero_remision AS BIGINT)) FROM remisiones");
                        rs = ps.executeQuery();
                        long nextNum = rs.next() && rs.getObject(1) != null ? rs.getLong(1) + 1 : 1;
                        ps.close();

                        // Insertar la nueva remisión
                        ps = conn.prepareStatement("INSERT INTO remisiones(numero_remision, fecha_remision, id_cliente, estado_remision, id_usuario) VALUES(?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
                        ps.setString(1, String.format("%08d", nextNum));
                        ps.setDate(2, java.sql.Date.valueOf(java.time.LocalDate.now()));
                        ps.setInt(3, 1); // Asignar un cliente por defecto, si es necesario
                        ps.setString(4, "Pendiente");
                        ps.setInt(5, idUsuarioLogueado);
                        ps.executeUpdate();
                        
                        rs = ps.getGeneratedKeys();
                        if (rs.next()) {
                            conn.commit(); // Confirmar la transacción
                            out.print("exito_creado:" + rs.getInt(1));
                        } else {
                            throw new SQLException("No se pudo obtener el ID de la remisión creada.");
                        }
                    }
                } catch (SQLException e) {
                    conn.rollback(); // Revertir en caso de error
                    out.print("error_bd: " + e.getMessage());
                } finally {
                    conn.setAutoCommit(true); // Restaurar el modo auto-commit
                }
                break;
            case "listar":
                String estadoFiltro = request.getParameter("estado_filtro");
                String listSql = "SELECT r.id_remision, r.numero_remision, r.fecha_remision, r.estado_remision, c.nombre_empresa, v.chapa, p.nombre_completo "
                    + "FROM remisiones r JOIN cliente c ON r.id_cliente = c.id_cliente "
                    + "LEFT JOIN vehiculos v ON r.id_vehiculo = v.id "
                    + "LEFT JOIN Personales p ON r.id_personal = p.id ";
                if (estadoFiltro != null && !estadoFiltro.isEmpty() && !"Todos".equals(estadoFiltro)) listSql += " WHERE r.estado_remision = ?";
                listSql += " ORDER BY r.fecha_remision DESC;";
                ps = conn.prepareStatement(listSql);
                if (estadoFiltro != null && !estadoFiltro.isEmpty() && !"Todos".equals(estadoFiltro)) ps.setString(1, estadoFiltro);
                rs = ps.executeQuery();
                if (!rs.isBeforeFirst()) {
                    out.print("<tr><td colspan='8' class='text-center py-4'>No hay remisiones registradas.</td></tr>");
                } else {
                    while (rs.next()) {
                        %><tr><td><%= rs.getInt("id_remision") %></td><td><%= rs.getString("numero_remision") %></td><td><%= rs.getDate("fecha_remision") %></td><td><%= rs.getString("nombre_empresa") %></td><td><%= rs.getString("chapa") != null ? rs.getString("chapa") : "N/A" %></td><td><%= rs.getString("nombre_completo") != null ? rs.getString("nombre_completo") : "N/A" %></td><td><%= rs.getString("estado_remision") %></td><td><a style="cursor: pointer" onclick="datosModifRemision(<%= rs.getInt("id_remision") %>)" class="text-blue-600 hover:text-blue-900 mx-1"><i class="fas fa-edit"></i></a><% if (!"Anulada".equalsIgnoreCase(rs.getString("estado_remision"))) { %><a style="cursor: pointer" onclick="confirmarAnularRemisionDesdeTabla(<%= rs.getInt("id_remision") %>)" class="text-red-600 hover:text-red-900 mx-1"><i class="fas fa-trash-alt"></i></a><% } %></td></tr><%
                    }
                }
                break;
            case "anularRemision":
                int id_remision_anular = Integer.parseInt(request.getParameter("id_remision"));
                if ("Anulada".equals(obtenerEstadoRemision(id_remision_anular, conn))) { out.print("error_validacion: La remisión ya está Anulada."); return; }
                ps = conn.prepareStatement("UPDATE remisiones SET estado_remision = 'Anulada' WHERE id_remision = ?");
                ps.setInt(1, id_remision_anular);
                if (ps.executeUpdate() > 0) out.print("exito"); else out.print("error: No se pudo anular la remisión.");
                break;
            case "finalizarRemision":
                conn.setAutoCommit(false);
                try {
                    int id_remision_finalizar = Integer.parseInt(request.getParameter("id_remision"));
                    String idClienteStr = request.getParameter("id_cliente");
                    String idVehiculoStr = request.getParameter("id_vehiculo");
                    String idPersonalStr = request.getParameter("id_personal");
                    if (idClienteStr == null || idClienteStr.isEmpty()) {
                        out.print("error_validacion: Debe seleccionar un Cliente.");
                        conn.rollback(); return;
                    }
                    if (idVehiculoStr == null || idVehiculoStr.isEmpty()) {
                        out.print("error_validacion: Debe seleccionar un Vehículo.");
                        conn.rollback(); return;
                    }
                    if (idPersonalStr == null || idPersonalStr.isEmpty()) {
                        out.print("error_validacion: Debe seleccionar un Personal.");
                        conn.rollback(); return;
                    }
                    if (!"Pendiente".equals(obtenerEstadoRemision(id_remision_finalizar, conn))) {
                        out.print("error_validacion: Solo se pueden finalizar remisiones en estado 'Pendiente'.");
                        conn.rollback(); return;
                    }
                    if (contarDetallesRemision(id_remision_finalizar, conn) == 0) {
                        out.print("error_validacion: No se puede finalizar una remisión sin detalles.");
                        conn.rollback(); return;
                    }
                    
                    java.sql.Date fecha_remision = java.sql.Date.valueOf(request.getParameter("fecha_remision"));
                    String fecha_entrega_str = request.getParameter("fecha_entrega");
                    java.sql.Date fecha_entrega = (fecha_entrega_str != null && !fecha_entrega_str.isEmpty()) ? java.sql.Date.valueOf(fecha_entrega_str) : null;
                    ps = conn.prepareStatement("UPDATE remisiones SET fecha_remision=?, fecha_entrega=?, id_cliente=?, id_vehiculo=?, id_personal=? WHERE id_remision=?");
                    ps.setDate(1, fecha_remision);
                    ps.setDate(2, fecha_entrega);
                    ps.setInt(3, Integer.parseInt(idClienteStr));
                    ps.setInt(4, Integer.parseInt(idVehiculoStr));
                    ps.setInt(5, Integer.parseInt(idPersonalStr));
                    ps.setInt(6, id_remision_finalizar);
                    ps.executeUpdate();
                    ps.close();

                    ps = conn.prepareStatement("UPDATE remisiones SET estado_remision = 'Finalizada' WHERE id_remision = ?");
                    ps.setInt(1, id_remision_finalizar);
                    if (ps.executeUpdate() > 0) {
                        conn.commit();
                        out.print("exito");
                    } else { throw new SQLException("No se pudo finalizar la remisión."); }
                } catch(SQLException e) {
                    conn.rollback();
                    out.print("error_validacion: " + e.getMessage().replace("java.sql.SQLException: ", ""));
                } catch(Exception e) {
                    conn.rollback();
                    out.print("error_inesperado: " + e.getMessage());
                } finally {
                    conn.setAutoCommit(true);
                }
                break;
            case "listarDetalles":
                ps = conn.prepareStatement("SELECT * FROM detalle_remision WHERE id_remision = ?");
                ps.setInt(1, Integer.parseInt(request.getParameter("id_remision")));
                rs = ps.executeQuery();
                if (!rs.isBeforeFirst()) {
                    out.print("<tr><td colspan='4' class='text-center text-gray-500 py-4'>No hay detalles.</td></tr>");
                } else {
                    while (rs.next()) {
                        %><tr><td><%= rs.getString("descripcion_item") %></td><td><%= String.format("%.2f", rs.getDouble("cantidad")) %></td><td><%= String.format("%.2f", rs.getDouble("precio_unitario")) %></td><td><a style="cursor: pointer" onclick="editarDetalleRemision(<%= rs.getInt("id_detalle_remision") %>, '<%= URLEncoder.encode(rs.getString("descripcion_item"), "UTF-8") %>', <%= rs.getDouble("cantidad") %>, <%= rs.getDouble("precio_unitario") %>)" class="text-green-500"><i class="fas fa-edit"></i></a> <a style="cursor: pointer" onclick="removerDetalleRemision(<%= rs.getInt("id_detalle_remision") %>)" class="text-red-500"><i class="fas fa-trash-alt"></i></a></td></tr><%
                    }
                }
                break;
            case "guardarDetalle":
            case "modificarDetalle":
                int id_remision_detalle = Integer.parseInt(request.getParameter("id_remision_detalle"));
                if (!"Pendiente".equals(obtenerEstadoRemision(id_remision_detalle, conn))) {
                    out.print("error_validacion: Solo se pueden alterar detalles en remisiones 'Pendientes'.");
                    return;
                }
                String descripcion_item = request.getParameter("descripcion_item") != null ? URLDecoder.decode(request.getParameter("descripcion_item"), "UTF-8") : "";
                String cantidadStr = request.getParameter("cantidad");
                double cantidad = (cantidadStr != null && !cantidadStr.isEmpty()) ? Double.parseDouble(cantidadStr) : 0;
                if(descripcion_item.isEmpty()){
                     out.print("error_validacion: El combustible es obligatorio.");
                     return;
                }
                if(cantidad <= 0) {
                    out.print("error_validacion: La cantidad debe ser un número mayor que cero.");
                    return;
                }
                
                double precio_unitario = Double.parseDouble(request.getParameter("precio_unitario"));
                if ("guardarDetalle".equals(operationType)) {
                    ps = conn.prepareStatement("INSERT INTO detalle_remision(id_remision, descripcion_item, cantidad, precio_unitario) VALUES(?, ?, ?, ?)");
                    ps.setInt(1, id_remision_detalle);
                    ps.setString(2, descripcion_item);
                    ps.setDouble(3, cantidad);
                    ps.setDouble(4, precio_unitario);
                } else {
                    ps = conn.prepareStatement("UPDATE detalle_remision SET descripcion_item=?, cantidad=?, precio_unitario=? WHERE id_detalle_remision=?");
                    ps.setString(1, descripcion_item);
                    ps.setDouble(2, cantidad);
                    ps.setDouble(3, precio_unitario);
                    ps.setInt(4, Integer.parseInt(request.getParameter("id_detalle")));
                }
                ps.executeUpdate();
                out.print("exito");
                break;

            case "eliminarDetalle":
                ps = conn.prepareStatement("DELETE FROM detalle_remision WHERE id_detalle_remision = ?");
                ps.setInt(1, Integer.parseInt(request.getParameter("id_detalle")));
                ps.executeUpdate();
                out.print("exito");
                break;
                
            default:
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("error: tipo de operación no reconocido");
                break;
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        out.print("error_inesperado: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
        if (ps != null) try { ps.close(); } catch (SQLException e) { e.printStackTrace(); }
        if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
%>