<%-- File: Remisiones.jsp --%>
<!doctype html>
<html lang="en">
    <%@ include file="header.jsp" %>
    <%
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return;
        }
    %>

    <div class="app-content">
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
        <style>
            .table > thead > tr > th {
                background-color: #0EA57B !important;
                color: white !important;
            }
            #remisionModal .modal-content {
                border-radius: 0.75rem;
                display: flex;
                flex-direction: column;
                height: 90vh;
            }
            .modal-header-custom-color {
                background-color: #0E7B61;
                color: white;
            }
            .modal-body-scrollable {
                overflow-y: auto;
                flex-grow: 1;
            }
            .modal-footer-sticky {
                border-top: 1px solid #dee2e6;
                background-color: #f8f9fa;
                padding: 1rem;
                flex-shrink: 0;
            }
            .btn {
                padding: 0.75rem 1.5rem;
                border-radius: 0.5rem;
                font-weight: 600;
            }
            .table-custom {
                width: 100%;
                border-collapse: collapse;
            }
            .table-custom th, .table-custom td {
                padding: 0.75rem;
                text-align: left;
                border-bottom: 1px solid #e5e7eb;
            }
            .table-custom thead th {
                background-color: #f9fafb;
                font-weight: 700;
                text-transform: uppercase;
            }
            #infoModal .modal-dialog, #confirmarModal .modal-dialog {
                max-width: 400px;
                margin: 5rem auto;
            }
            #infoModal .modal-content, #confirmarModal .modal-content {
                height: auto;
            }
            /* Styling for validation messages list */
            #infoModal .modal-body ul {
                list-style-type: none;
                padding-left: 0;
            }
            #infoModal .modal-body li {
                background-color: #fef2f2;
                color: #991b1b;
                padding: 0.75rem;
                border-radius: 0.375rem;
                margin-bottom: 0.5rem;
                border-left: 4px solid #ef4444;
            }
        </style>

        <div class="container mx-auto bg-white shadow-xl rounded-lg p-8 mt-5">
            <div class="flex justify-center mb-6">
                <%-- BOTÓN ACTUALIZADO --%>
                <button type="button" class="btn btn-success" onclick="abrirOCrearRemisionPendiente()">
                    <i class="fas fa-plus-circle mr-2"></i>Abrir/Crear Remisión Pendiente
                </button>
            </div>

            <div class="flex justify-end mb-4">
                <label for="filtroEstado" class="block text-sm font-medium text-gray-700 mr-2 self-center">Filtrar por Estado:</label>
                <select id="filtroEstado" class="mt-1 block rounded-md p-2" onchange="rellenarRemisiones(this.value)">
                    <option value="Todos">Todos</option>
                    <option value="Pendiente">Pendiente</option>
                    <option value="Anulada">Anulada</option>
                    <option value="Finalizada">Finalizada</option>
                </select>
            </div>

            <div class="overflow-x-auto">
                <table class="table table-striped table-hover">
                    <thead>
                        <tr>
                            <th>ID</th><th>N° Remisión</th><th>Fecha Emisión</th>
                            <th>Cliente</th><th>Vehículo</th><th>Personal</th>
                            <th>Estado</th><th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="listaRemisiones"></tbody>
                </table>
            </div>

            <div class="modal fade" id="remisionModal" tabindex="-1">
                <div class="modal-dialog modal-xl">
                    <form id="remisionForm" name="remisionForm">
                        <div class="modal-content">
                            <div class="modal-header modal-header-custom-color p-4">
                                <h5 class="modal-title text-xl font-semibold" id="remisionModalLabel">Remisión</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                            </div>
                            <div class="modal-body modal-body-scrollable p-6">
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <input type="hidden" name="id_remision" id="idRemision" value="">
                                    <input type="hidden" name="id_usuario" id="idUsuario" value="<%= session.getAttribute("idUsuarioLogueado")%>">
                                    <div>
                                        <label for="numero_remision">Número de Remisión</label>
                                        <input type="text" class="form-control bg-light" name="numero_remision" id="numero_remision" required readonly>
                                    </div>
                                    <div>
                                        <label for="fecha_remision">Fecha de Remisión</label>
                                        <input type="date" class="form-control" name="fecha_remision" id="fecha_remision" required>
                                    </div>
                                    <div>
                                        <label for="fecha_entrega">Fecha de Entrega</label>
                                        <input type="date" class="form-control" name="fecha_entrega" id="fecha_entrega">
                                    </div>
                                    <div>
                                        <label for="id_cliente">Cliente</label>
                                        <select class="form-select" name="id_cliente" id="id_cliente" required></select>
                                    </div>
                                    <div>
                                        <label for="id_vehiculo">Vehículo</label>
                                        <select class="form-select" name="id_vehiculo" id="id_vehiculo" required></select>
                                    </div>
                                    <div>
                                        <label for="id_personal">Personal</label>
                                        <select class="form-select" name="id_personal" id="id_personal" required></select>
                                    </div>
                                </div>
                                <div class="mt-4 border-top pt-4">
                                    <h6 class="mb-3">Detalles de Remisión</h6>
                                    <button type="button" class="btn btn-primary mb-3" id="btnAgregarDetalle" onclick="agregarDetalleRemision()">
                                        <i class="fas fa-plus-circle me-2"></i>Agregar Detalle
                                    </button>
                                    <div class="table-responsive">
                                        <table class="table-custom min-w-full">
                                            <thead><tr><th>Descripción</th><th>Cantidad</th><th>Precio Unitario</th><th>Acciones</th></tr></thead>
                                            <tbody id="listaDetallesRemision"></tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer modal-footer-sticky">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                                <button type="button" class="btn btn-danger" id="anularRemisionBtn" onclick="confirmarAnularRemision()">Anular</button>
                                <button type="button" class="btn btn-success" id="finalizarRemisionBtn" onclick="confirmarFinalizarRemision()">Finalizar y Guardar</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>

            <div class="modal fade" id="detalleRemisionModal" tabindex="-1">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header modal-header-custom-color p-4">
                            <h5 class="modal-title" id="detalleRemisionModalLabel">Agregar/Modificar Detalle</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                        </div>
                        <div class="modal-body p-4">
                            <form id="detalleForm" name="detalleForm">
                                <input type="hidden" name="id_remision_detalle" id="idRemisionDetalle" value="">
                                <input type="hidden" name="id_detalle" id="idDetalle" value="">
                                <input type="hidden" name="campoDetalle" id="campoDetalle" value="">
                                <div class="mb-3">
                                    <label for="descripcion_item" class="form-label">Descripción (Combustible)</label>
                                    <select class="form-select" name="descripcion_item" id="descripcion_item" onchange="obtenerPrecioCombustible()" required></select>
                                </div>
                                <div class="mb-3">
                                    <label for="cantidad" class="form-label">Cantidad</label>
                                    <input type="number" step="0.01" class="form-control" name="cantidad" id="cantidad" required min="0.01">
                                </div>
                                <div class="mb-3">
                                    <label for="precio_unitario" class="form-label">Precio Unitario</label>
                                    <input type="number" step="0.01" class="form-control bg-light" name="precio_unitario" id="precio_unitario" required readonly>
                                </div>
                            </form>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                            <button type="button" class="btn btn-primary" id="guardarDetalleBtn">Guardar Detalle</button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="modal fade" id="infoModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content">
                        <div class="modal-header"><h5 class="modal-title" id="infoModalLabel">Mensaje</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                        <div class="modal-body" id="infoModalBody"></div>
                        <div class="modal-footer"><button type="button" class="btn btn-primary" data-bs-dismiss="modal">Aceptar</button></div>
                    </div></div></div>
            <div class="modal fade" id="confirmarModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content">
                        <div class="modal-header bg-warning"><h5 class="modal-title" id="confirmarModalLabel">Confirmar Acción</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                        <div class="modal-body" id="confirmarModalBody"></div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                            <button type="button" class="btn btn-warning" id="confirmarAccionBtn">Confirmar</button>
                        </div>
                    </div></div></div>

        </div>

        <script>
            let currentRemisionId = null;
            let currentRemisionEstado = null;
            const CONTROLLER_URL = "../controles/Control_remisiones.jsp";
            let remisionModal, detalleModal, infoModal, confirmarModal;

            $(document).ready(function () {
                remisionModal = new bootstrap.Modal(document.getElementById('remisionModal'));
                detalleModal = new bootstrap.Modal(document.getElementById('detalleRemisionModal'));
                infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
                confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

                rellenarRemisiones($('#filtroEstado').val());
                $('#guardarDetalleBtn').click(guardarDetalle);
            });

            const cargarClientes = () => $.get(CONTROLLER_URL, {campo: 'listarClientes'}, data => $("#id_cliente").html('<option value="">Seleccione...</option>' + data));
            const cargarVehiculos = () => $.get(CONTROLLER_URL, {campo: 'listarVehiculos'}, data => $("#id_vehiculo").html('<option value="">Seleccione...</option>' + data));
            const cargarPersonales = () => $.get(CONTROLLER_URL, {campo: 'listarPersonales'}, data => $("#id_personal").html('<option value="">Seleccione...</option>' + data));
            const cargarCombustibles = () => $.get(CONTROLLER_URL, {campo: 'listarCombustibles'}, data => $("#descripcion_item").html('<option value="">Seleccione...</option>' + data));

            const showInfo = (message, title = "Mensaje") => {
                $('#infoModalLabel').text(title);
                const messageHtml = '<ul><li>' + message + '</li></ul>';
                $('#infoModalBody').html(messageHtml);
                infoModal.show();
            };

            const showConfirm = (message, onConfirm) => {
                $('#confirmarModalBody').html(message);
                confirmarModal.show();
                $('#confirmarAccionBtn').off('click').on('click', () => {
                    onConfirm();
                    confirmarModal.hide();
                });
            };

            function rellenarRemisiones(estadoFiltro = 'Todos') {
                $.get(CONTROLLER_URL, {campo: 'listar', estado_filtro: estadoFiltro}, data => $("#listaRemisiones").html(data));
            }

            function resetRemisionForm() {
                $("#remisionForm")[0].reset();
                currentRemisionId = null;
                currentRemisionEstado = null;
                $('#listaDetallesRemision').html('');
                $('#remisionModalLabel').text('Remisión');
            }

            // FUNCIÓN JAVASCRIPT ACTUALIZADA
            function abrirOCrearRemisionPendiente() {
                $.post(CONTROLLER_URL, {campo: 'obtenerOCrearPendiente'}, res => {
                    const respuesta = res.trim();
                    let idRemision;

                    if (respuesta.startsWith("exito_creado:")) {
                        idRemision = respuesta.split(":")[1];
                        showInfo("Nueva remisión pendiente creada.");
                        datosModifRemision(idRemision);
                    } else if (respuesta.startsWith("exito_encontrado:")) {
                        idRemision = respuesta.split(":")[1];
                        // No mostramos mensaje, solo abrimos la remisión existente
                        datosModifRemision(idRemision);
                    } else {
                        showInfo("Error al procesar la remisión: " + respuesta, "Error");
                    }
                }).fail(() => showInfo("Error de comunicación al procesar la remisión.", "Error de Red"));
            }

            function datosModifRemision(idRemision) {
                resetRemisionForm();
                $.get(CONTROLLER_URL, {campo: 'obtenerRemisionPorId', id_remision: idRemision}, data => {
                    try {
                        const remision = JSON.parse(data.trim());
                        currentRemisionId = remision.id_remision;
                        currentRemisionEstado = remision.estado_remision;

                        $("#idRemision").val(remision.id_remision);
                        $("#numero_remision").val(remision.numero_remision);
                        $("#fecha_remision").val(remision.fecha_remision);
                        $("#fecha_entrega").val(remision.fecha_entrega === 'null' ? '' : remision.fecha_entrega);
                        $('#remisionModalLabel').text(`Remisión N° ${remision.numero_remision}`);

                        $.when(cargarClientes(), cargarVehiculos(), cargarPersonales()).done(() => {
                            $("#id_cliente").val(remision.id_cliente);
                            $("#id_vehiculo").val(remision.id_vehiculo === null ? '' : remision.id_vehiculo);
                            $("#id_personal").val(remision.id_personal === null ? '' : remision.id_personal);
                        });

                        rellenarDetallesRemision(remision.id_remision);
                        const isEditable = !(remision.estado_remision === 'Anulada' || remision.estado_remision === 'Finalizada');
                        $("#remisionForm :input").prop('disabled', !isEditable);
                        $("#numero_remision").prop('disabled', true);
                        $("#btnAgregarDetalle, #anularRemisionBtn, #finalizarRemisionBtn").toggle(isEditable);

                        remisionModal.show();
                    } catch (e) {
                        showInfo("No se pudieron cargar los datos de la remisión.");
                        console.error("Parse error:", e, "Data:", data);
                    }
                }).fail(() => showInfo("Error al obtener datos de la remisión."));
            }

            function validateRemisionForm() {
                if (!$('#id_cliente').val()) {
                    showInfo("Debe seleccionar un Cliente.", "Campo Requerido");
                    return false;
                }
                if (!$('#id_vehiculo').val()) {
                    showInfo("Debe seleccionar un Vehículo.", "Campo Requerido");
                    return false;
                }
                if (!$('#id_personal').val()) {
                    showInfo("Debe seleccionar un Personal.", "Campo Requerido");
                    return false;
                }
                if (!$('#fecha_remision').val()) {
                    showInfo("Debe seleccionar una Fecha de Remisión.", "Campo Requerido");
                    return false;
                }
                return true;
            }

            function validateDetalleForm() {
                if (!$('#descripcion_item').val()) {
                    showInfo("Debe seleccionar un Combustible.", "Campo de Detalle Requerido");
                    return false;
                }
                const cantidad = parseFloat($('#cantidad').val());
                if (isNaN(cantidad) || cantidad <= 0) {
                    showInfo("La Cantidad debe ser un número mayor que cero.", "Campo de Detalle Requerido");
                    return false;
                }
                return true;
            }

            const confirmarFinalizarRemision = () => {
                if (validateRemisionForm()) {
                    showConfirm("¿Seguro que desea FINALIZAR esta remisión? Los datos del encabezado se guardarán.", finalizarRemision);
                }
            }

            function finalizarRemision() {
                const formData = $("#remisionForm").serialize() + "&campo=finalizarRemision";
                $.post(CONTROLLER_URL, formData, res => {
                    const response = res.trim();
                    if (response === 'exito') {
                        showInfo("Remisión finalizada exitosamente.");
                        remisionModal.hide();
                        rellenarRemisiones($('#filtroEstado').val());
                    } else {
                        showInfo(response.replace('error_validacion:', ''), 'Error de Validación');
                    }
                }).fail(() => showInfo("Error de comunicación al finalizar."));
            }

            const confirmarAnularRemision = () => showConfirm("¿Seguro que desea ANULAR esta remisión?", () => anularRemision(currentRemisionId));

            function confirmarAnularRemisionDesdeTabla(id) {
                showConfirm("¿Seguro que desea ANULAR esta remisión?", () => anularRemision(id));
            }

            function anularRemision(id) {
                $.post(CONTROLLER_URL, {campo: 'anularRemision', id_remision: id}, res => {
                    if (res.trim() === 'exito') {
                        showInfo('Remisión anulada');
                        if (remisionModal)
                            remisionModal.hide();
                        rellenarRemisiones($('#filtroEstado').val());
                    } else {
                        showInfo('Error al anular: ' + res);
                    }
                });
            }

            // --- Detail Functions ---
            const rellenarDetallesRemision = id => $.get(CONTROLLER_URL, {campo: 'listarDetalles', id_remision: id}, data => $('#listaDetallesRemision').html(data));

            function agregarDetalleRemision() {
                $('#detalleForm')[0].reset();
                $('#idRemisionDetalle').val(currentRemisionId);
                $('#idDetalle').val('');
                $('#campoDetalle').val('guardarDetalle');
                $('#detalleRemisionModalLabel').text('Agregar Nuevo Detalle');
                cargarCombustibles().done(() => detalleModal.show());
            }

            function guardarDetalle() {
                if (validateDetalleForm()) {
                    const formData = $('#detalleForm').serialize();
                    $.post(CONTROLLER_URL, formData, res => {
                        const response = res.trim();
                        if (response === 'exito') {
                            detalleModal.hide();
                            rellenarDetallesRemision(currentRemisionId);
                        } else {
                            showInfo(response.replace('error_validacion:', ''), 'Error de Validación');
                        }
                    });
                }
            }

            function editarDetalleRemision(idDetalle, desc, cant, precio) {
                if (currentRemisionEstado === 'Anulada' || currentRemisionEstado === 'Finalizada') {
                    showInfo("No se pueden editar detalles de una remisión " + currentRemisionEstado + ".");
                    return;
                }
                $("#detalleForm")[0].reset();
                $("#idRemisionDetalle").val(currentRemisionId);
                $("#idDetalle").val(idDetalle);
                $('#campoDetalle').val('modificarDetalle');
                $("#cantidad").val(cant);
                $("#precio_unitario").val(precio);
                $('#detalleRemisionModalLabel').text('Modificar Detalle');
                cargarCombustibles().done(() => {
                    $("#descripcion_item").val(decodeURIComponent(desc));
                    detalleModal.show();
                });
            }

            function removerDetalleRemision(idDetalle) {
                showConfirm("¿Seguro que desea eliminar este detalle?", () => {
                    $.post(CONTROLLER_URL, {campoDetalle: 'eliminarDetalle', id_detalle: idDetalle}, res => {
                        if (res.trim() === 'exito') {
                            rellenarDetallesRemision(currentRemisionId);
                        } else {
                            showInfo('Error al eliminar detalle: ' + res);
                        }
                    });
                });
            }

            function obtenerPrecioCombustible() {
                const nombreCombustible = $("#descripcion_item").val();
                if (nombreCombustible) {
                    $.get(CONTROLLER_URL, {campo: 'obtenerPrecioCombustible', nombre_combustible: nombreCombustible}, data => {
                        const precio = parseFloat(data.trim());
                        $("#precio_unitario").val(!isNaN(precio) ? precio.toFixed(2) : "0.00");
                    }).fail(() => {
                        $("#precio_unitario").val("0.00");
                        showInfo("Error al obtener el precio del combustible.");
                    });
                } else {
                    $("#precio_unitario").val("0.00");
                }
            }
        </script>
    </div>
</div>
<%@include file="footer.jsp" %>
</html>