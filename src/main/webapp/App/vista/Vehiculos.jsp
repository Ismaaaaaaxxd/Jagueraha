<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="es">
    <%@ include file="header.jsp" %>
    <%
        // Verificar sesión y permisos
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Vehículos</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#vehiculoModal" onclick="nuevoRegistro()">
                    <i class="fas fa-car-side me-2"></i>Agregar Vehículo
                </button>
                <form action="${pageContext.request.contextPath}/reporteVehiculos" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Marca</th>
                                <th scope="col">Modelo</th>
                                <th scope="col">Descripción</th>
                                <th scope="col">Color</th>
                                <th scope="col">Chapa</th>
                                <th scope="col">Capacidad</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadovehiculos">
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="vehiculoModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="vehiculoModalLabel">Agregar Vehículo</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="id_marca" class="form-label">Marca</label>
                                <select class="form-control" name="id_marca" id="id_marca" required></select>
                            </div>
                            <div class="mb-3">
                                <label for="id_modelo" class="form-label">Modelo</label>
                                <select class="form-control" name="id_modelo" id="id_modelo" required disabled>
                                    <option value="">Seleccione una marca primero</option>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label for="descripcion" class="form-label">Descripción</label>
                                <input type="text" class="form-control" name="descripcion" id="descripcion" required>
                            </div>
                            <div class="mb-3">
                                <label for="color" class="form-label">Color</label>
                                <input type="text" class="form-control" name="color" id="color" required>
                            </div>
                            <div class="mb-3">
                                <label for="chapa" class="form-label">Chapa</label>
                                <input type="text" class="form-control" name="chapa" id="chapa" required>
                            </div>
                            <div class="mb-3">
                                <label for="capacidad" class="form-label">Capacidad del Tanque (Litros)</label>
                                <input type="number" class="form-control" name="capacidad" id="capacidad" step="0.01" required>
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
    let vehiculoModal, infoModal, confirmarModal;

    $(document).ready(function () {
        vehiculoModal = new bootstrap.Modal(document.getElementById('vehiculoModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();

        $('#vehiculoModal').on('hidden.bs.modal', nuevoRegistro);

        $('#id_marca').change(function () {
            const marcaId = $(this).val();
            const modeloSelect = $('#id_modelo');

            modeloSelect.html('<option value="">Cargando...</option>').prop('disabled', true);

            if (marcaId) {
                $.post('../controles/Vehiculos_control.jsp', {campo: 'listarModelos', id_marca: marcaId}, function (response) {
                    modeloSelect.html('<option value="">Seleccione un modelo</option>' + response).prop('disabled', false);
                });
            } else {
                modeloSelect.html('<option value="">Seleccione una marca primero</option>');
            }
        });

        $('#guardarRegistro').click(function () {
            if ($('#id_marca').val() === '') {
                showInfo("Debe seleccionar una Marca.", "Error");
                return;
            }
            if ($('#id_modelo').val() === '') {
                showInfo("Debe seleccionar un Modelo.", "Error");
                return;
            }
            if ($('#descripcion').val().trim() === '') {
                showInfo("El campo 'Descripción' no puede estar vacío.", "Error");
                return;
            }
            if ($('#color').val().trim() === '') {
                showInfo("El campo 'Color' no puede estar vacío.", "Error");
                return;
            }
            if ($('#chapa').val().trim() === '') {
                showInfo("El campo 'Chapa' no puede estar vacío.", "Error");
                return;
            }
            if ($('#capacidad').val().trim() === '' || isNaN($('#capacidad').val()) || $('#capacidad').val() <= 0) {
                showInfo("La 'Capacidad del Tanque' debe ser un número positivo.", "Error");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Vehiculos_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    vehiculoModal.hide();
                    rellenar();
                    showInfo("Vehículo guardado exitosamente.", "Éxito");
                } else if (trimmedResponse === "chapa_existe") {
                    showInfo("Ya existe un vehículo con ese número de chapa.", "Error");
                } else {
                    showInfo("Error inesperado del servidor: " + trimmedResponse, "Error");
                }
            }).fail(() => showInfo("Error de comunicación con el servidor.", "Error de Red"));
        });
    });

    // ===== FUNCIÓN FALTANTE AÑADIDA AQUÍ =====
    function rellenar() {
        $.get("../controles/Vehiculos_control.jsp", {campo: 'listar'}, data => $("#listadovehiculos").html(data));
    }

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

    function cargarMarcas(callback) {
        $.post('../controles/Vehiculos_control.jsp', {campo: 'listarMarcas'}, function (response) {
            $('#id_marca').html('<option value="">Seleccione una marca</option>' + response);
            if (callback)
                callback();
        });
    }

    function cargarModelos(marcaId, modeloId) {
        const modeloSelect = $('#id_modelo');
        modeloSelect.prop('disabled', true).html('<option value="">Cargando...</option>');
        if (marcaId) {
            $.post('../controles/Vehiculos_control.jsp', {campo: 'listarModelos', id_marca: marcaId}, function (response) {
                modeloSelect.html('<option value="">Seleccione un modelo</option>' + response).prop('disabled', false);
                if (modeloId) {
                    modeloSelect.val(modeloId);
                }
            });
        }
    }

    function datosModif(id, marcaId, modeloId, descripcion, color, chapa, capacidad) {
        $("#pk").val(id);
        $("#descripcion").val(descripcion);
        $("#color").val(color);
        $("#chapa").val(chapa);
        $("#capacidad").val(capacidad);
        $("#campo").val("modificar");
        $('#vehiculoModalLabel').text('Modificar Vehículo');

        cargarMarcas(function () {
            $('#id_marca').val(marcaId);
            cargarModelos(marcaId, modeloId);
        });

        vehiculoModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#vehiculoModalLabel').text('Agregar Vehículo');
        $('#id_modelo').html('<option value="">Seleccione una marca primero</option>').prop('disabled', true);
        cargarMarcas();
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este vehículo?", "Confirmar Eliminación", () => {
            $.post("../controles/Vehiculos_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Vehículo eliminado exitosamente.", "Éxito");
                } else if (trimmedResponse === "vehiculo_con_mantenimiento") {
                    showInfo("Este vehículo no puede ser eliminado porque tiene registros de mantenimiento asociados.", "Acción Denegada");
                } else {
                    showInfo('Error al eliminar: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación.', "Error de Red"));
        });
    }
</script>

<%@include file="footer.jsp" %>
</body>
</html>