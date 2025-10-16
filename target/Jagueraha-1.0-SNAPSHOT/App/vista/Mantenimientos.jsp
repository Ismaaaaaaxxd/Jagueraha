<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="es">
    <%@include file="header.jsp" %>
    <%
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return;
        }
        String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
        boolean tieneAcceso = rolUsuarioLogueado != null
                && (rolUsuarioLogueado.equals("cajero")
                || rolUsuarioLogueado.equals("administrador")
                || rolUsuarioLogueado.equals("gerente"));
        if (!tieneAcceso) {
    %>
    <div class="app-content">
        <div class="container-fluid"><div class="text-center mt-5">
                <h3 class="mb-0 text-danger">Acceso Denegado</h3>
                <p>No tiene los permisos para acceder a esta sección.</p>
            </div></div>
    </div>
    <%
        out.println("</div></main></div>");
    %><%@include file="footer.jsp" %><%
                    out.println("</body></html>");
                    return;
                }
    %>

    <style>
        .table > thead > tr > th {
            background-color: #0EA57B !important;
            color: white !important;
        }
    </style>

    <div class="app-content-header">
        <div class="container-fluid">
            <div class="row">
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Mantenimientos</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">
            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#mantenimientoModal" onclick="nuevoRegistro()">
                    <i class="fas fa-tools me-2"></i>Registrar Mantenimiento
                </button>
                <form action="${pageContext.request.contextPath}/reporteMantenimientos" method="get" target="_blank" class="m-0">
                    <button type="submit" class="btn btn-success">
                        <i class="fas fa-print me-2"></i>Generar Reporte
                    </button>
                </form>
            </div>

            <div class="card">
                <div class="card-body p-0">
                    <table class="table table-striped table-hover">
                        <thead>
                            <tr>
                                <th scope="col">ID</th>
                                <th scope="col">Vehículo (Chapa)</th>
                                <th scope="col">Fecha</th>
                                <th scope="col">Kilometraje</th>
                                <th scope="col">Tipo de Mantenimiento</th>
                                <th scope="col">Costo (Gs.)</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadoMantenimientos"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="mantenimientoModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="mantenimientoModalLabel">Registrar Mantenimiento</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="idVehiculo" class="form-label">Vehículo</label>
                                <select class="form-control" name="idVehiculo" id="idVehiculo" required></select>
                            </div>
                            <div class="mb-3">
                                <label for="fechaMantenimiento" class="form-label">Fecha del Mantenimiento</label>
                                <input type="date" class="form-control" name="fechaMantenimiento" id="fechaMantenimiento" required>
                            </div>
                            <div class="mb-3">
                                <label for="kilometraje" class="form-label">Kilometraje</label>
                                <input type="number" class="form-control" name="kilometraje" id="kilometraje" required>
                            </div>
                            <div class="mb-3">
                                <label for="tipoMantenimiento" class="form-label">Tipo de Mantenimiento</label>
                                <input type="text" class="form-control" name="tipoMantenimiento" id="tipoMantenimiento" placeholder="Ej: Cambio de aceite y filtros" required>
                            </div>
                            <div class="mb-3">
                                <label for="costo" class="form-label">Costo Total (Gs.)</label>
                                <input type="number" class="form-control" name="costo" id="costo" required>
                            </div>
                            <div class="mb-3">
                                <label for="tallerResponsable" class="form-label">Taller o Responsable (Opcional)</label>
                                <input type="text" class="form-control" name="tallerResponsable" id="tallerResponsable">
                            </div>
                        </form>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                        <button type="button" class="btn btn-primary" id="guardarRegistro">Guardar</button>
                    </div>
                </div>
            </div>
        </div>

        <div class="modal fade" id="infoModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content">
                    <div class="modal-header"><h5 class="modal-title" id="infoModalLabel"></h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                    <div class="modal-body" id="infoModalBody"></div>
                    <div class="modal-footer"><button type="button" class="btn btn-primary" data-bs-dismiss="modal">Aceptar</button></div>
                </div></div></div>

        <div class="modal fade" id="confirmarModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content">
                    <div class="modal-header bg-danger text-white"><h5 class="modal-title" id="confirmarModalLabel">Confirmar Acción</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
                    <div class="modal-body" id="confirmarModalBody"></div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="button" class="btn btn-danger" id="confirmarAccionBtn">Confirmar</button>
                    </div>
                </div></div></div>
    </div>
</div>
</main>
</div>

<script>
    let mantenimientoModal, infoModal, confirmarModal;

    $(document).ready(function () {
        mantenimientoModal = new bootstrap.Modal(document.getElementById('mantenimientoModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();
        $('#mantenimientoModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            if ($('#idVehiculo').val() === '') {
                showInfo("Debe seleccionar un Vehículo.", "Error");
                return;
            }
            if ($('#fechaMantenimiento').val() === '') {
                showInfo("El campo 'Fecha' no puede estar vacío.", "Error");
                return;
            }
            if ($('#kilometraje').val().trim() === '' || isNaN($('#kilometraje').val()) || $('#kilometraje').val() < 0) {
                showInfo("El 'Kilometraje' debe ser un número válido y no negativo.", "Error");
                return;
            }
            if ($('#tipoMantenimiento').val().trim() === '') {
                showInfo("El 'Tipo de Mantenimiento' no puede estar vacío.", "Error");
                return;
            }
            if ($('#costo').val().trim() === '' || isNaN($('#costo').val()) || $('#costo').val() < 0) {
                showInfo("El 'Costo' debe ser un número válido y no negativo.", "Error");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Mantenimientos_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    mantenimientoModal.hide();
                    rellenar();
                    showInfo("Registro guardado exitosamente.", "Éxito");
                } else {
                    showInfo("Error al guardar: " + trimmedResponse, "Error del Servidor");
                }
            }).fail(() => showInfo("Error de comunicación con el servidor.", "Error de Red"));
        });
    });

    function rellenar() {
        $.get("../controles/Mantenimientos_control.jsp", {campo: 'listar'}, data => $("#listadoMantenimientos").html(data));
    }

    function cargarVehiculos(idVehiculoSeleccionado) {
        $.get("../controles/Mantenimientos_control.jsp", {campo: 'listarVehiculos'}, function (data) {
            $("#idVehiculo").html('<option value="">Seleccione un Vehículo</option>' + data);
            if (idVehiculoSeleccionado) {
                $("#idVehiculo").val(idVehiculoSeleccionado);
            }
        });
    }

    function datosModif(pk, id_vehiculo, fecha, km, tipo, costo, taller) {
        $("#pk").val(pk);
        $("#fechaMantenimiento").val(fecha);
        $("#kilometraje").val(km);
        $("#tipoMantenimiento").val(tipo);
        $("#costo").val(costo);
        $("#tallerResponsable").val(taller);
        $("#campo").val("modificar");
        $('#mantenimientoModalLabel').text("Modificar Mantenimiento");
        cargarVehiculos(id_vehiculo);
        mantenimientoModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#mantenimientoModalLabel').text("Registrar Mantenimiento");
        cargarVehiculos();
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este registro?", "Confirmar Eliminación", () => {
            $.post("../controles/Mantenimientos_control.jsp", {campo: 'eliminar', pk: id}, response => {
                if (response.trim() === "exito") {
                    rellenar();
                    showInfo("Registro eliminado exitosamente.", "Éxito");
                } else {
                    showInfo('Error al eliminar: ' + response.trim(), "Error");
                }
            }).fail(() => showInfo('Error de comunicación.', "Error de Red"));
        });
    }

    // ==========================================================
    // INICIO DE LAS FUNCIONES JAVASCRIPT COMPLETAS
    // ==========================================================
    const showInfo = (message, title = "Alerta") => {
        $('#infoModalLabel').text(title);
        $('#infoModalBody').text(message);
        infoModal.show();
    };

    const showConfirm = (message, title, onConfirm) => {
        $('#confirmarModalLabel').text(title);
        $('#confirmarModalBody').text(message);
        confirmarModal.show();
        $('#confirmarAccionBtn').off('click').on('click', () => {
            onConfirm();
            confirmarModal.hide();
        });
    };
    // ==========================================================
    // FIN DE LAS FUNCIONES JAVASCRIPT COMPLETAS
    // ==========================================================
</script>

<%@include file="footer.jsp" %>
</body>
</html>