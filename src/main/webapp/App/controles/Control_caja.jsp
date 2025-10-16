<%@page contentType="application/json;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="../conexion/Conexion.jsp" %>
<%@page import="java.sql.*, java.time.*, java.util.Locale, jakarta.json.*, java.util.Optional" %>

<%!
    // Clase interna para encapsular los datos de una sesión de caja activa.
    private static class SesionActiva {
        final int id;
        final double saldoInicial;
        SesionActiva(int id, double saldoInicial) {
            this.id = id;
            this.saldoInicial = saldoInicial;
        }
        public int getId() { return id; }
        public double getSaldoInicial() { return saldoInicial; }
    }

    // Busca en la base de datos la última sesión que tenga el estado 'ABIERTA'.
    private Optional<SesionActiva> obtenerSesionActiva(Connection conn) throws SQLException {
        String sql = "SELECT id_sesion, saldo_inicial_efectivo FROM caja_sesiones WHERE estado = 'ABIERTA' ORDER BY fecha_apertura DESC, hora_apertura DESC LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return Optional.of(new SesionActiva(rs.getInt("id_sesion"), rs.getDouble("saldo_inicial_efectivo")));
            }
        }
        return Optional.empty();
    }
%>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    String tipo = request.getParameter("campo");
    if (conn == null) {
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        out.print("{\"status\":\"error\", \"message\":\"Error de conexión a la base de datos.\"}");
        return;
    }
    if (tipo == null || tipo.trim().isEmpty()) {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        out.print("{\"status\":\"error\", \"message\":\"Tipo de operación no especificado.\"}");
        return;
    }

    try {
        Optional<SesionActiva> sesionOpt = obtenerSesionActiva(conn);
        switch (tipo) {

            case "verificarEstado": {
                JsonObjectBuilder json = Json.createObjectBuilder();
                if (sesionOpt.isPresent()) {
                    json.add("estado", "ABIERTA").add("id_sesion", sesionOpt.get().getId());
                } else {
                    json.add("estado", "CERRADA");
                    String sqlUltimoCierre = "SELECT saldo_final_contado_efectivo FROM caja_sesiones WHERE estado = 'CERRADA' ORDER BY fecha_cierre DESC, hora_cierre DESC LIMIT 1";
                    try (PreparedStatement ps = conn.prepareStatement(sqlUltimoCierre); ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            json.add("ultimoCierre", rs.getDouble("saldo_final_contado_efectivo"));
                        }
                    }
                }
                out.print(json.build().toString());
                break;
            }

            case "abrirCaja": {
                response.setContentType("text/plain;charset=UTF-8");
                if (sesionOpt.isPresent()) {
                    response.setStatus(HttpServletResponse.SC_CONFLICT);
                    out.print("Ya existe una sesión de caja abierta.");
                    return;
                }
                double saldoInicial = Double.parseDouble(request.getParameter("saldo_inicial"));
                int idUsuario = Integer.parseInt(request.getParameter("id_usuario_apertura"));
                String sql = "INSERT INTO caja_sesiones(fecha_apertura, hora_apertura, saldo_inicial_efectivo, id_usuario_apertura, estado) VALUES (?, ?, ?, ?, 'ABIERTA')";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setDate(1, java.sql.Date.valueOf(LocalDate.now()));
                    ps.setTime(2, Time.valueOf(LocalTime.now()));
                    ps.setDouble(3, saldoInicial);
                    ps.setInt(4, idUsuario);
                    ps.executeUpdate();
                    out.print("exito");
                }
                break;
            }

            case "obtenerEstadoCaja": {
                if (!sesionOpt.isPresent()) {
                    out.print("{\"error\":\"No hay caja abierta\"}");
                    return;
                }
                SesionActiva sesion = sesionOpt.get();
                double saldoEfectivoCalculado = sesion.getSaldoInicial();
                String sqlEfectivo = "SELECT SUM(CASE WHEN tipo_movimiento IN ('VENTA', 'INGRESO') THEN monto ELSE -monto END) as total_efectivo FROM caja_movimientos WHERE id_sesion = ? AND metodo_pago = 'Efectivo'";
                try (PreparedStatement psEfectivo = conn.prepareStatement(sqlEfectivo)) {
                    psEfectivo.setInt(1, sesion.getId());
                    try (ResultSet rs = psEfectivo.executeQuery()) {
                        if (rs.next()) {
                            saldoEfectivoCalculado += rs.getDouble("total_efectivo");
                        }
                    }
                }

                JsonObjectBuilder json = Json.createObjectBuilder()
                        .add("saldo_total_efectivo", saldoEfectivoCalculado);
                out.print(json.build().toString());
                break;
            }

            case "listarMovimientosHoy": {
                response.setContentType("text/html;charset=UTF-8");
                if (!sesionOpt.isPresent()) {
                    out.print("<tr><td colspan='7' class='text-center py-4'>No hay una sesión de caja abierta.</td></tr>");
                    return;
                }
                String sql = "SELECT m.id_movimiento, m.hora_movimiento, m.tipo_movimiento, m.descripcion, m.monto, m.metodo_pago, u.nombre FROM caja_movimientos m JOIN Usuarios u ON m.id_usuario_registro = u.id WHERE m.id_sesion = ? ORDER BY m.hora_movimiento DESC";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, sesionOpt.get().getId());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.isBeforeFirst()) {
                            out.print("<tr><td colspan='7' class='text-center py-4'>No hay movimientos en esta sesión.</td></tr>");
                        } else {
                            while (rs.next()) {
%>
<tr>
    <td><%= rs.getTime("hora_movimiento").toLocalTime().format(java.time.format.DateTimeFormatter.ofPattern("HH:mm"))%></td>
    <td><%= rs.getString("tipo_movimiento")%></td>
    <td><%= rs.getString("descripcion")%></td>
    <td><%= rs.getString("metodo_pago")%></td>
    <td><%= String.format(Locale.forLanguageTag("es-PY"), "%,.0f", rs.getDouble("monto"))%></td>
    <td><%= rs.getString("nombre")%></td>
    <td><a style="cursor: pointer" class="text-danger" onclick="confirmarEliminarMovimiento(<%= rs.getInt("id_movimiento")%>)"><i class="fas fa-trash-alt"></i></a></td>
</tr>
<%
                            }
                        }
                    }
                }
                break;
            }

            case "agregarMovimiento": {
                response.setContentType("text/plain;charset=UTF-8");
                if (!sesionOpt.isPresent()) {
                    out.print("error_sesion: No hay una caja abierta para registrar el movimiento.");
                    return;
                }
                String sql = "INSERT INTO caja_movimientos(id_sesion, fecha_movimiento, hora_movimiento, tipo_movimiento, descripcion, monto, id_usuario_registro, metodo_pago) VALUES(?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, sesionOpt.get().getId());
                    ps.setDate(2, java.sql.Date.valueOf(LocalDate.now()));
                    ps.setTime(3, Time.valueOf(LocalTime.now()));
                    ps.setString(4, request.getParameter("tipo_movimiento"));
                    ps.setString(5, request.getParameter("descripcion"));
                    ps.setDouble(6, Double.parseDouble(request.getParameter("monto")));
                    ps.setInt(7, Integer.parseInt(request.getParameter("id_usuario_registro")));
                    ps.setString(8, request.getParameter("metodo_pago"));
                    ps.executeUpdate();
                    out.print("exito");
                }
                break;
            }

            case "realizarArqueo": {
                if (!sesionOpt.isPresent()) {
                    out.print("{\"status\":\"error\", \"message\":\"No hay ninguna caja abierta para cerrar.\"}");
                    return;
                }
                SesionActiva sesion = sesionOpt.get();
                double saldoContado = Double.parseDouble(request.getParameter("saldo_contado_efectivo"));
                int idUsuarioCierre = Integer.parseInt(request.getParameter("id_usuario_arqueo"));

                double saldoSistema = sesion.getSaldoInicial();
                String sqlMovsEfectivo = "SELECT SUM(CASE WHEN tipo_movimiento IN ('VENTA', 'INGRESO') THEN monto ELSE -monto END) FROM caja_movimientos WHERE id_sesion = ? AND metodo_pago = 'Efectivo'";
                try (PreparedStatement psEfec = conn.prepareStatement(sqlMovsEfectivo)) {
                    psEfec.setInt(1, sesion.getId());
                    ResultSet rsEfec = psEfec.executeQuery();
                    if (rsEfec.next()) {
                        saldoSistema += rsEfec.getDouble(1);
                    }
                }

                double diferencia = saldoContado - saldoSistema;
                String sqlIngresos = "SELECT metodo_pago, SUM(monto) as total_ingreso FROM caja_movimientos WHERE id_sesion = ? AND tipo_movimiento IN ('INGRESO', 'VENTA') GROUP BY metodo_pago";
                JsonObjectBuilder ingresosBuilder = Json.createObjectBuilder();
                try (PreparedStatement ps = conn.prepareStatement(sqlIngresos)) {
                    ps.setInt(1, sesion.getId());
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            ingresosBuilder.add(rs.getString("metodo_pago"), rs.getDouble("total_ingreso"));
                        }
                    }
                }
                String sqlUpdate = "UPDATE caja_sesiones SET fecha_cierre = ?, hora_cierre = ?, saldo_final_sistema_efectivo = ?, saldo_final_contado_efectivo = ?, diferencia = ?, id_usuario_cierre = ?, estado = 'CERRADA' WHERE id_sesion = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlUpdate)) {
                    ps.setDate(1, java.sql.Date.valueOf(LocalDate.now()));
                    ps.setTime(2, Time.valueOf(LocalTime.now()));
                    ps.setDouble(3, saldoSistema);
                    ps.setDouble(4, saldoContado);
                    ps.setDouble(5, diferencia);
                    ps.setInt(6, idUsuarioCierre);
                    ps.setInt(7, sesion.getId());
                    ps.executeUpdate();
                    JsonObjectBuilder res = Json.createObjectBuilder().add("status", "exito").add("saldoSistema", saldoSistema).add("saldoContado", saldoContado).add("diferencia", diferencia).add("ingresos_desglose", ingresosBuilder.build());
                    out.print(res.build().toString());
                }
                break;
            }

            case "eliminarMovimiento": {
                response.setContentType("text/plain;charset=UTF-8");
                if (!sesionOpt.isPresent()) {
                    out.print("error: No hay una sesión activa para eliminar movimientos.");
                    return;
                }
                int idMovimiento = Integer.parseInt(request.getParameter("id_movimiento"));
                String sql = "DELETE FROM caja_movimientos WHERE id_movimiento = ? AND id_sesion = ?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, idMovimiento);
                    ps.setInt(2, sesionOpt.get().getId());
                    if (ps.executeUpdate() > 0) {
                        out.print("exito");
                    } else {
                        out.print("error: Movimiento no encontrado en la sesión actual.");
                    }
                }
                break;
            }
            default:
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"status\":\"error\", \"message\":\"Tipo de operación no reconocido.\"}");
                break;
        }
    } catch (Exception e) {
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        out.print("{\"status\":\"error\", \"message\":\"Error interno: " + e.getMessage().replace("\"", "'") + "\"}");
        e.printStackTrace();
    } finally {
        if (conn != null) try {
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>