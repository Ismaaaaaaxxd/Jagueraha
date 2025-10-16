<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.PreparedStatement" %>
<%@page import="java.sql.Statement" %>
<%@page import="java.sql.ResultSet" %>
<%@page import="java.sql.SQLException" %>
<%@page import="jakarta.servlet.http.HttpServletResponse" %>
<%@page import="java.util.List" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.sql.Date" %>
<%@page import="java.net.URLEncoder" %>
<%@page import="java.text.DecimalFormat" %>
<%@page import="jakarta.json.Json" %>
<%@page import="jakarta.json.JsonObjectBuilder" %>
<%@page import="jakarta.json.JsonObject" %>

<%!
    /**
     * Escapes characters in a string to be safely used in a JavaScript literal.
     * This prevents SyntaxError when data contains single quotes or other special characters.
     * @param s The string to escape.
     * @return The escaped string.
     */
    private String escapeJs(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\")
                .replace("'", "\\'")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
    }

    /**
     * Formats a double value to a string with two decimal places, using a period as the decimal separator.
     * @param value The double value to format.
     * @return The formatted string.
     */
    private String formatDouble(double value) {
        DecimalFormat df = new DecimalFormat("#.00");
        // Ensure the decimal separator is a period for JavaScript compatibility.
        return df.format(value).replace(',', '.');
    }

    /**
     * Recalculates and updates the total amounts (subtotal, IVA, total_pagar) for a given invoice
     * based on its detail lines.
     * @param idFactura The ID of the invoice to recalculate.
     * @param conn The database connection.
     * @throws SQLException if a database access error occurs.
     */
    private void recalcularTotalesFactura(int idFactura, Connection conn) throws SQLException {
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            // Calculate sums from detail lines
            String selectDetailsTotalsSql = "SELECT COALESCE(SUM(subtotal_item), 0.0) AS total_subtotal, COALESCE(SUM(monto_iva_item), 0.0) AS total_iva FROM detalles_factura WHERE id_factura = ?";
            ps = conn.prepareStatement(selectDetailsTotalsSql);
            ps.setInt(1, idFactura);
            rs = ps.executeQuery();

            double newSubtotal = 0.0;
            double newMontoIva = 0.0;
            if (rs.next()) {
                newSubtotal = rs.getDouble("total_subtotal");
                newMontoIva = rs.getDouble("total_iva");
            }
            rs.close();
            ps.close();

            // Get the total discount from the main invoice
            String selectFacturaInfoSql = "SELECT descuento_total FROM facturas WHERE id_factura = ?";
            ps = conn.prepareStatement(selectFacturaInfoSql);
            ps.setInt(1, idFactura);
            rs = ps.executeQuery();
            double descuentoTotal = 0.0;
            if (rs.next()) {
                descuentoTotal = rs.getDouble("descuento_total");
            }
            rs.close();
            ps.close();

            // Calculate the new grand total
            double newTotalPagar = newSubtotal + newMontoIva - descuentoTotal;

            // Update the main invoice record
            String updateFacturaTotalsSql = "UPDATE facturas SET subtotal = ?, monto_iva = ?, total_pagar = ? WHERE id_factura = ?";
            ps = conn.prepareStatement(updateFacturaTotalsSql);
            ps.setDouble(1, newSubtotal);
            ps.setDouble(2, newMontoIva);
            ps.setDouble(3, newTotalPagar);
            ps.setInt(4, idFactura);
            ps.executeUpdate();
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) {}
            if (ps != null) try { ps.close(); } catch (SQLException e) {}
        }
    }

    /**
     * Retrieves the current status of an invoice.
     * @param idFactura The ID of the invoice.
     * @param conn The database connection.
     * @return The status string (e.g., "Pendiente", "Finalizada") or null if not found.
     * @throws SQLException if a database access error occurs.
     */
    private String obtenerEstadoFactura(int idFactura, Connection conn) throws SQLException {
        PreparedStatement ps = null;
        ResultSet rs = null;
        String estado = null;
        try {
            String sql = "SELECT estado_factura FROM facturas WHERE id_factura = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, idFactura);
            rs = ps.executeQuery();
            if (rs.next()) {
                estado = rs.getString("estado_factura");
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException e) {}
            if (ps != null) try { ps.close(); } catch (SQLException e) {}
        }
        return estado;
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
    String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
    int idUsuarioLogueado = (session.getAttribute("idUsuarioLogueado") != null) ? (Integer) session.getAttribute("idUsuarioLogueado") : 0;
    
    try {
        if (conn == null) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("error_bd: Error de conexión a la base de datos.");
            return;
        }

        // --- AJAX Endpoints for Populating Select Dropdowns ---
        if ("listarClientes".equals(tipo)) {
            String sql = "SELECT id_cliente, nombre_empresa FROM cliente ORDER BY nombre_empresa";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + rs.getInt("id_cliente") + "'>" + escapeJs(rs.getString("nombre_empresa")) + "</option>");
            }
            return;
        } else if ("listarCombustibles".equals(tipo)) {
            String sql = "SELECT id_combustible, nombre FROM combustibles ORDER BY nombre";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + escapeJs(rs.getString("nombre")) + "'>" + escapeJs(rs.getString("nombre")) + "</option>");
            }
            return;
        } else if ("listarCiudades".equals(tipo)) {
            String sql = "SELECT id, nombre FROM Ciudades ORDER BY nombre";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + escapeJs(rs.getString("nombre")) + "'>" + escapeJs(rs.getString("nombre")) + "</option>");
            }
            return;
        } else if ("listarVehiculos".equals(tipo)) {
            String sql = "SELECT id, chapa FROM vehiculos ORDER BY chapa";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + escapeJs(rs.getString("chapa")) + "'>" + escapeJs(rs.getString("chapa")) + "</option>");
            }
            return;
        } else if ("listarPersonales".equals(tipo)) {
            String sql = "SELECT id, Nombre_completo FROM Personales ORDER BY Nombre_completo";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + escapeJs(rs.getString("Nombre_completo")) + "'>" + escapeJs(rs.getString("Nombre_completo")) + "</option>");
            }
            return;
        } else if ("listarRemisiones".equals(tipo)) {
            String sql = "SELECT id_remision, numero_remision FROM remisiones ORDER BY numero_remision";
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                out.print("<option value='" + rs.getInt("id_remision") + "'>" + escapeJs(rs.getString("numero_remision")) + "</option>");
            }
            return;
        }

        String operationType = (tipoDetalle != null) ? tipoDetalle : tipo;

        switch (operationType) {
            case "obtenerFacturaPorId": {
                int id_factura = Integer.parseInt(request.getParameter("id_factura"));
                String sql = "SELECT * FROM facturas WHERE id_factura = ?";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, id_factura);
                rs = ps.executeQuery();
                if (rs.next()) {
                    JsonObjectBuilder jsonBuilder = Json.createObjectBuilder()
                        .add("id_factura", rs.getInt("id_factura"))
                        .add("numero_factura", rs.getString("numero_factura"))
                        .add("fecha_emision", rs.getDate("fecha_emision").toString())
                        .add("fecha_vencimiento", (rs.getDate("fecha_vencimiento") != null) ? rs.getDate("fecha_vencimiento").toString() : "null")
                        .add("id_cliente", rs.getInt("id_cliente"))
                        .add("id_usuario", rs.getInt("id_usuario"))
                        .add("metodo_pago", rs.getString("metodo_pago"))
                        .add("subtotal", rs.getDouble("subtotal"))
                        .add("descuento_total", rs.getDouble("descuento_total"))
                        .add("monto_iva", rs.getDouble("monto_iva"))
                        .add("total_pagar", rs.getDouble("total_pagar"))
                        .add("moneda", rs.getString("moneda"))
                        .add("estado_factura", rs.getString("estado_factura"));
                    out.print(jsonBuilder.build().toString());
                } else {
                    out.print("no_encontrado");
                }
                break;
            }

            case "crearFacturaPendiente": {
                int id_usuario_creacion = Integer.parseInt(request.getParameter("id_usuario"));
                String checkPendingSql = "SELECT id_factura FROM facturas WHERE id_usuario = ? AND estado_factura = 'Pendiente' LIMIT 1";
                ps = conn.prepareStatement(checkPendingSql);
                ps.setInt(1, id_usuario_creacion);
                rs = ps.executeQuery();
                if (rs.next()) {
                    out.print("existe_pendiente:" + rs.getInt("id_factura"));
                } else {
                    rs.close();
                    ps.close();

                    String maxNumSql = "SELECT MAX(CAST(numero_factura AS BIGINT)) FROM facturas";
                    ps = conn.prepareStatement(maxNumSql);
                    rs = ps.executeQuery();
                    long nextNum = rs.next() && rs.getObject(1) != null ? rs.getLong(1) + 1 : 1;
                    String finalNumeroFactura = String.format("%08d", nextNum);
                    rs.close();
                    ps.close();

                    String insertSql = "INSERT INTO facturas(numero_factura, fecha_emision, id_cliente, metodo_pago, moneda, id_usuario, estado_factura, subtotal, monto_iva, descuento_total, total_pagar) VALUES(?, ?, ?, ?, ?, ?, ?, 0, 0, 0, 0)";
                    ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
                    ps.setString(1, finalNumeroFactura);
                    ps.setDate(2, java.sql.Date.valueOf(java.time.LocalDate.now()));
                    ps.setInt(3, 1); // Default client ID
                    ps.setString(4, "Efectivo");
                    ps.setString(5, "PYG");
                    ps.setInt(6, id_usuario_creacion);
                    ps.setString(7, "Pendiente");
                    ps.executeUpdate();
                    rs = ps.getGeneratedKeys();
                    if (rs.next()) {
                        out.print("exito_creado:" + rs.getInt(1));
                    }
                }
                break;
            }

            case "listar": {
                String estadoFiltro = request.getParameter("estado_filtro");
                String sql = "SELECT f.id_factura, f.numero_factura, f.fecha_emision, c.nombre_empresa AS nombre_cliente, u.nombre AS nombre_usuario, f.total_pagar, f.moneda, f.estado_factura "
                           + "FROM facturas f JOIN cliente c ON f.id_cliente = c.id_cliente JOIN Usuarios u ON f.id_usuario = u.id ";
                if (!"Todos".equals(estadoFiltro)) {
                    sql += " WHERE f.estado_factura = ?";
                }
                sql += " ORDER BY f.fecha_emision DESC, f.id_factura DESC";
                
                ps = conn.prepareStatement(sql);
                if (!"Todos".equals(estadoFiltro)) {
                    ps.setString(1, estadoFiltro);
                }
                rs = ps.executeQuery();

                while (rs.next()) {
                    String idFacturaForJs = String.valueOf(rs.getInt("id_factura"));
                %>
                <tr onclick="abrirFacturaParaModificar(<%= idFacturaForJs %>)" style="cursor: pointer;">
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getInt("id_factura") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getString("numero_factura") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getDate("fecha_emision") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getString("nombre_cliente") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getString("nombre_usuario") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= String.format("%,.0f", rs.getDouble("total_pagar")).replace(",", ".") + " " + rs.getString("moneda") %></td>
                    <td class="px-6 py-4 whitespace-nowrap"><%= rs.getString("estado_factura") %></td>
                    <td class="px-6 py-4 whitespace-nowrap">
                        <a onclick="event.stopPropagation(); abrirFacturaParaModificar(<%= idFacturaForJs %>)" class="text-blue-600 hover:text-blue-900 mx-1"><i class="fas fa-edit"></i></a>
                    </td>
                </tr>
                <%
                }
                break;
            }
            
            case "anularFactura":
            case "finalizarFactura": {
                int id_factura = Integer.parseInt(request.getParameter("id_factura"));
                String estadoActual = obtenerEstadoFactura(id_factura, conn);
                String nuevoEstado = "anularFactura".equals(operationType) ? "Anulada" : "Finalizada";
                
                if (("finalizarFactura".equals(operationType) && !"Pendiente".equals(estadoActual)) || ("anularFactura".equals(operationType) && "Anulada".equals(estadoActual))) {
                    out.print("error_estado: La factura no se puede " + ("anularFactura".equals(operationType) ? "anular" : "finalizar") + " desde su estado actual '" + estadoActual + "'.");
                    return;
                }

                String sql = "UPDATE facturas SET estado_factura = ? WHERE id_factura = ?";
                ps = conn.prepareStatement(sql);
                ps.setString(1, nuevoEstado);
                ps.setInt(2, id_factura);
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    out.print("exito");
                } else {
                    out.print("error_actualizacion: No se pudo actualizar la factura.");
                }
                break;
            }

            case "listarDetalles": {
                int id_factura = Integer.parseInt(request.getParameter("id_factura"));
                String sql = "SELECT df.*, rem.numero_remision FROM detalles_factura df LEFT JOIN remisiones rem ON df.id_remision = rem.id_remision WHERE df.id_factura = ?";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, id_factura);
                rs = ps.executeQuery();
                if (!rs.isBeforeFirst()) {
                    out.print("<tr><td colspan='9' class='text-center py-4'>No hay detalles registrados.</td></tr>");
                } else {
                    while (rs.next()) {
                        String idDetalle = String.valueOf(rs.getInt("id_detalle"));
                        String idFactura = String.valueOf(rs.getInt("id_factura"));
                        String descServicio = escapeJs(rs.getString("descripcion_servicio"));
                        String tipoCombustible = escapeJs(rs.getString("tipo_combustible"));
                        String cantidad = formatDouble(rs.getDouble("cantidad"));
                        String unidadMedida = escapeJs(rs.getString("unidad_medida"));
                        String precioUnitario = formatDouble(rs.getDouble("precio_unitario"));
                        String alicuotaIva = formatDouble(rs.getDouble("alicuota_iva"));
                        String origenTransporte = escapeJs(rs.getString("origen_transporte"));
                        String destinoTransporte = escapeJs(rs.getString("destino_transporte"));
                        int idRemisionInt = rs.getInt("id_remision");
                        String idRemision = rs.wasNull() ? "" : String.valueOf(idRemisionInt);
                        String patenteVehiculo = escapeJs(rs.getString("patente_vehiculo"));
                        String nombreConductor = escapeJs(rs.getString("nombre_conductor"));
                    %>
                    <tr>
                        <td><%= rs.getString("descripcion_servicio") %></td>
                        <td><%= rs.getString("tipo_combustible") %></td>
                        <td><%= String.format("%.3f", rs.getDouble("cantidad")) %></td>
                        <td><%= rs.getString("nombre_conductor") %></td>
                        <td><%= rs.getString("patente_vehiculo") %></td>
                        <td><%= rs.getString("numero_remision") != null ? rs.getString("numero_remision") : "" %></td>
                        <td><%= String.format("%,.0f", rs.getDouble("subtotal_item")).replace(",", ".") %></td>
                        <td><%= String.format("%,.0f", rs.getDouble("monto_iva_item")).replace(",", ".") %></td>
                        <td>
                            <a style="cursor: pointer" onclick="editarDetalleFactura(<%= idDetalle %>, <%= idFactura %>, '<%= descServicio %>', '<%= tipoCombustible %>', <%= cantidad %>, '<%= unidadMedida %>', <%= precioUnitario %>, <%= alicuotaIva %>, '<%= origenTransporte %>', '<%= destinoTransporte %>', '<%= idRemision %>', '<%= patenteVehiculo %>', '<%= nombreConductor %>')" class="text-green-500 hover:text-green-700 mx-1"><i class="fas fa-edit"></i></a>
                            <a style="cursor: pointer" onclick="removerDetalleFactura(<%= idDetalle %>, <%= idFactura %>)" class="text-red-500 hover:text-red-700 mx-1"><i class="fas fa-trash-alt"></i></a>
                        </td>
                    </tr>
                    <%
                    }
                }
                break;
            }

            case "guardarDetalle":
            case "modificarDetalle": {
                conn.setAutoCommit(false);
                try {
                    int id_factura = Integer.parseInt(request.getParameter("id_factura_detalle"));
                    String sql;
                    if ("guardarDetalle".equals(operationType)) {
                        sql = "INSERT INTO detalles_factura (id_factura, descripcion_servicio, tipo_combustible, cantidad, unidad_medida, precio_unitario, subtotal_item, alicuota_iva, monto_iva_item, origen_transporte, destino_transporte, id_remision, patente_vehiculo, nombre_conductor) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                    } else {
                        sql = "UPDATE detalles_factura SET id_factura=?, descripcion_servicio=?, tipo_combustible=?, cantidad=?, unidad_medida=?, precio_unitario=?, subtotal_item=?, alicuota_iva=?, monto_iva_item=?, origen_transporte=?, destino_transporte=?, id_remision=?, patente_vehiculo=?, nombre_conductor=? WHERE id_detalle=?";
                    }
                    ps = conn.prepareStatement(sql);
                    ps.setInt(1, id_factura);
                    ps.setString(2, request.getParameter("descripcion_servicio"));
                    ps.setString(3, request.getParameter("tipo_combustible"));
                    ps.setDouble(4, Double.parseDouble(request.getParameter("cantidad")));
                    ps.setString(5, request.getParameter("unidad_medida"));
                    ps.setDouble(6, Double.parseDouble(request.getParameter("precio_unitario")));
                    ps.setDouble(7, Double.parseDouble(request.getParameter("subtotal_item")));
                    ps.setDouble(8, Double.parseDouble(request.getParameter("alicuota_iva")));
                    ps.setDouble(9, Double.parseDouble(request.getParameter("monto_iva_item")));
                    ps.setString(10, request.getParameter("origen_transporte"));
                    ps.setString(11, request.getParameter("destino_transporte"));
                    String idRemisionStr = request.getParameter("id_remision");
                    if (idRemisionStr != null && !idRemisionStr.isEmpty()) {
                        ps.setInt(12, Integer.parseInt(idRemisionStr));
                    } else {
                        ps.setNull(12, java.sql.Types.INTEGER);
                    }
                    ps.setString(13, request.getParameter("patente_vehiculo"));
                    ps.setString(14, request.getParameter("nombre_conductor"));
                    if ("modificarDetalle".equals(operationType)) {
                        ps.setInt(15, Integer.parseInt(request.getParameter("id_detalle")));
                    }
                    ps.executeUpdate();
                    ps.close();

                    recalcularTotalesFactura(id_factura, conn);
                    conn.commit();
                    out.print("exito");

                } catch (Exception e) {
                    conn.rollback();
                    throw e;
                } finally {
                    conn.setAutoCommit(true);
                }
                break;
            }

            case "eliminarDetalle": {
                conn.setAutoCommit(false);
                try {
                    int id_detalle = Integer.parseInt(request.getParameter("id_detalle"));
                    int id_factura = Integer.parseInt(request.getParameter("id_factura"));
                    
                    ps = conn.prepareStatement("DELETE FROM detalles_factura WHERE id_detalle = ?");
                    ps.setInt(1, id_detalle);
                    ps.executeUpdate();
                    ps.close();

                    recalcularTotalesFactura(id_factura, conn);
                    conn.commit();
                    out.print("exito");

                } catch (Exception e) {
                    conn.rollback();
                    throw e;
                } finally {
                    conn.setAutoCommit(true);
                }
                break;
            }

            default:
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("error: tipo de operación no reconocido: " + operationType);
                break;
        }
    } catch (Exception e) {
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        out.print("error_inesperado: " + e.getMessage());
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>