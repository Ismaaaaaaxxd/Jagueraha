<%-- Archivo: Facturacion.jsp (Actualizado) --%>
<!doctype html>
<html lang="en">
    <%@ include file="header.jsp" %>
    <%
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return;
        }
    %>
    <%
        String error = (String) request.getAttribute("error");
        if (error != null) {
    %>
    <div style="color: red; font-weight: bold; margin: 10px 0;">
        <%= error%>
    </div>
    <%
        }
    %>

    <div class="app-content">
        <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">

        <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.5.1/jquery.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@4.5.2/dist/js/bootstrap.bundle.min.js"></script>

        <style>
            /* --- INICIO DE ESTILOS NUEVOS PARA MODAL CON SCROLL --- */
            /* Estilos para que el modal de factura tenga altura fija y scroll interno */
            #facturaModal .modal-content {
                height: 90vh; /* Altura fija al 90% de la ventana */
                display: flex;
                flex-direction: column;
            }
            #facturaModal .modal-body {
                overflow-y: auto; /* Habilita el scroll solo en el cuerpo del modal */
                flex-grow: 1; /* Permite que el cuerpo crezca para ocupar el espacio disponible */
            }
            #facturaModal .modal-footer {
                flex-shrink: 0; /* Evita que el footer se encoja */
                border-top: 1px solid #dee2e6;
            }
            /* --- FIN DE ESTILOS NUEVOS --- */

            .table > thead > tr > th {
                background-color: #0EA57B !important;
                color: white !important;
            }
            .modal-content {
                border-radius: 0.75rem;
            }
            .modal-header-custom-color {
                background-color: #0EA57B;
                color: white;
                border-top-left-radius: 0.75rem;
                border-top-right-radius: 0.75rem;
            }
            .btn {
                padding: 0.75rem 1.5rem;
                border-radius: 0.5rem;
                font-weight: 600;
                transition: all 0.2s ease-in-out;
            }
            .btn-primary {
                background-color: #4f46e5;
                color: white;
                border: none;
            }
            .btn-primary:hover {
                background-color: #4338ca;
            }
            .btn-success {
                background-color: #10b981;
                color: white;
                border: none;
            }
            .btn-success:hover {
                background-color: #059669;
            }
            .btn-danger {
                background-color: #ef4444;
                color: white;
                border: none;
            }
            .btn-danger:hover {
                background-color: #dc2626;
            }
            .btn-secondary {
                background-color: #6b7280;
                color: white;
                border: none;
            }
            .btn-secondary:hover {
                background-color: #4b5563;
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
                font-size: 0.875rem;
                color: #4b5563;
            }
            .table-custom tbody tr:nth-child(even) {
                background-color: #f9fafb;
            }
            .table-custom tbody tr:hover {
                background-color: #eef2ff;
            }

            #customMessageModal .modal-dialog,
            #confirmarEliminarModal .modal-dialog {
                max-width: 400px;
                margin: 5rem auto;
            }
            #customMessageModal .modal-content,
            #confirmarEliminarModal .modal-content {
                height: auto;
            }
            #customMessageModal .modal-content {
                border-radius: 0.75rem;
                box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            }
            #customMessageModal .modal-header {
                background-color: #4f46e5;
                color: white;
                border-top-left-radius: 0.75rem;
                border-top-right-radius: 0.75rem;
            }
            #customMessageModal .modal-footer {
                justify-content: center;
                border-top: none;
                padding-bottom: 1.5rem;
            }
            #detalleFacturaModal .modal-content {
                height: 85vh; /* Un poco más bajo para que no se sienta tan grande */
                display: flex;
                flex-direction: column;
            }
            #detalleFacturaModal .modal-body {
                overflow-y: auto;
                flex-grow: 1;
            }
            #detalleFacturaModal .modal-footer {
                flex-shrink: 0;
            }
        </style>

        <div class="container mx-auto bg-white shadow-xl rounded-lg p-8 mt-5">
            <%
                String rolUsuario = (String) session.getAttribute("rolUsuarioLogueado");
                boolean puedeCrearFactura = rolUsuario != null && (rolUsuario.equals("cajero") || rolUsuario.equals("administrador") || rolUsuario.equals("gerente"));
                boolean esConductor = rolUsuario != null && rolUsuario.equals("conductor");
            %>

            <div class="flex justify-center mb-6">
                <% if (puedeCrearFactura) { %>
                <button type="button" class="btn btn-success" onclick="crearNuevaFactura()">
                    <i class="fas fa-plus-circle mr-2"></i>Crear Factura Pendiente
                </button>
                <% }%>
            </div>

            <div class="flex justify-end mb-4">
                <label for="filtroEstado" class="block text-sm font-medium text-gray-700 mr-2 self-center">Filtrar por Estado:</label>
                <select id="filtroEstado" class="mt-1 block rounded-md border-gray-300 shadow-sm focus:border-indigo-300 focus:ring focus:ring-indigo-200 focus:ring-opacity-50 p-2" onchange="rellenarFacturas(this.value)">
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
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">ID</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Número Factura</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Fecha Emisión</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Cliente</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Usuario</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Total a Pagar</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Estado</th>
                            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="listaFacturas" class="bg-white divide-y divide-gray-200">
                    </tbody>
                </table>
            </div>

            <div class="modal fade" id="facturaModal" tabindex="-1" aria-labelledby="facturaModalLabel" aria-hidden="true">
                <div class="modal-dialog modal-xl">
                    <form id="facturaForm" name="facturaForm">
                        <div class="modal-content">
                            <div class="modal-header modal-header-custom-color p-4 rounded-t-lg">
                                <h5 class="modal-title text-xl font-semibold" id="facturaModalLabel">Factura</h5>
                                <button type="button" class="close text-white" data-dismiss="modal" aria-label="Cerrar">
                                    <span aria-hidden="true">&times;</span>
                                </button>
                            </div>

                            <div class="modal-body p-6"> 
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <input type="hidden" name="campo" id="campoFactura" value="modificar">
                                    <input type="hidden" name="id_factura" id="idFactura" value="">
                                    <input type="hidden" name="id_usuario" id="idUsuario" value="<%= session.getAttribute("idUsuarioLogueado") != null ? session.getAttribute("idUsuarioLogueado") : "0"%>">
                                    <input type="hidden" id="rolUsuario" value="<%= rolUsuario != null ? rolUsuario : ""%>">

                                    <div class="col-span-1">
                                        <label for="numero_factura" class="block text-sm font-medium text-gray-700">Número de Factura</label>
                                        <input type="text" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="numero_factura" id="numero_factura" required readonly>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="fecha_emision" class="block text-sm font-medium text-gray-700">Fecha de Emisión</label>
                                        <input type="date" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="fecha_emision" id="fecha_emision" required>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="fecha_vencimiento" class="block text-sm font-medium text-gray-700">Fecha de Vencimiento</label>
                                        <input type="date" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="fecha_vencimiento" id="fecha_vencimiento">
                                    </div>
                                    <div class="col-span-1">
                                        <label for="id_cliente" class="block text-sm font-medium text-gray-700">Cliente</label>
                                        <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="id_cliente" id="id_cliente" required>
                                            <option value="">Seleccione un cliente</option>
                                        </select>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="metodo_pago" class="block text-sm font-medium text-gray-700">Método de Pago</label>
                                        <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="metodo_pago" id="metodo_pago" required>
                                            <option value="Efectivo">Efectivo</option>
                                            <option value="Tarjeta">Tarjeta</option>
                                            <option value="Transferencia">Transferencia</option>
                                            <option value="Cheque">Cheque</option>
                                        </select>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="moneda" class="block text-sm font-medium text-gray-700">Moneda</label>
                                        <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="moneda" id="moneda" required readonly disabled>
                                            <option value="PYG" selected>PYG</option>
                                        </select>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="descuento_total" class="block text-sm font-medium text-gray-700">Descuento Total</label>
                                        <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="descuento_total" id="descuento_total" value="0.00">
                                    </div>
                                    <div class="col-span-1">
                                        <label for="subtotal" class="block text-sm font-medium text-gray-700">Subtotal</label>
                                        <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="subtotal" id="subtotal" readonly>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="monto_iva" class="block text-sm font-medium text-gray-700">Monto IVA</label>
                                        <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="monto_iva" id="monto_iva" readonly>
                                    </div>
                                    <div class="col-span-1">
                                        <label for="total_pagar" class="block text-sm font-medium text-gray-700">Total a Pagar</label>
                                        <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="total_pagar" id="total_pagar" readonly>
                                    </div>
                                </div>

                                <div class="col-span-2 mt-6 border-t pt-6 border-gray-200">
                                    <h6 class="text-lg font-semibold text-gray-800 mb-4">Detalles de Factura</h6>
                                    <button type="button" class="btn btn-primary mb-4" id="btnAgregarDetalle" onclick="agregarDetalleFactura()">
                                        <i class="fas fa-plus-circle mr-2"></i>Agregar Detalle
                                    </button>

                                    <div class="overflow-x-auto">
                                        <table class="table-custom min-w-full divide-y divide-gray-200" id="tablaDetallesFactura">
                                            <thead>
                                                <tr>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Descripción</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Tipo Combustible</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Cantidad</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Conductor</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Patente Vehículo</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">N° Remisión</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Subtotal Item</th>
                                                    <th class="px-3 py-2 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">IVA Item</th>
                                                    <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Acciones</th>
                                                </tr>
                                            </thead>
                                            <tbody id="listaDetallesFactura">
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>

                            <div class="modal-footer flex justify-end gap-3 border-t pt-4">
                                <button type="button" id="cerrarFacturaModal" class="btn btn-secondary" data-dismiss="modal">Cerrar</button>
                                <button type="button" class="btn btn-danger ml-2" id="anularFacturaBtn" onclick="confirmarAnularFactura()">Anular Factura</button>
                                <button type="button" class="btn btn-success ml-2" id="finalizarFacturaBtn" onclick="confirmarFinalizarFactura()">Finalizar Factura</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>

            <div class="modal fade" id="detalleFacturaModal" tabindex="-1" aria-labelledby="detalleFacturaModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                    <form id="detalleForm" name="detalleForm">
                        <div class="modal-content">
                            <div class="modal-header modal-header-custom-color p-4 rounded-t-lg">
                                <h5 class="modal-title text-xl font-semibold" id="detalleFacturaModalLabel">Agregar/Modificar Detalle</h5>
                                <button type="button" class="close text-white" data-dismiss="modal" aria-label="Cerrar">
                                    <span aria-hidden="true">&times;</span>
                                </button>
                            </div>
                            <div class="modal-body p-6">
                                <input type="hidden" name="campoDetalle" id="campoDetalle" value="guardarDetalle">
                                <input type="hidden" name="id_factura_detalle" id="idFacturaDetalle" value=""> 
                                <input type="hidden" name="id_detalle" id="idDetalle" value=""> 

                                <div class="mb-4">
                                    <label for="descripcion_servicio" class="block text-sm font-medium text-gray-700">Descripción del Servicio</label>
                                    <input type="text" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="descripcion_servicio" id="descripcion_servicio" required>
                                </div>
                                <div class="mb-4">
                                    <label for="tipo_combustible" class="block text-sm font-medium text-gray-700">Tipo de Combustible</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="tipo_combustible" id="tipo_combustible" required onchange="obtenerPrecioCombustible()">
                                        <option value="">Seleccione un tipo</option>
                                    </select>
                                </div>
                                <div class="mb-4">
                                    <label for="cantidad" class="block text-sm font-medium text-gray-700">Cantidad</label>
                                    <input type="number" step="0.001" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="cantidad" id="cantidad" required>
                                </div>
                                <div class="mb-4">
                                    <label for="unidad_medida" class="block text-sm font-medium text-gray-700">Unidad de Medida</label>
                                    <input type="text" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2 bg-gray-100" name="unidad_medida" id="unidad_medida" value="Litros" required readonly>
                                </div>
                                <div class="mb-4">
                                    <label for="precio_unitario" class="block text-sm font-medium text-gray-700">Precio Unitario</label>
                                    <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="precio_unitario" id="precio_unitario" required>
                                </div>
                                <div class="mb-4">
                                    <label for="alicuota_iva" class="block text-sm font-medium text-gray-700">Alícuota IVA (%)</label>
                                    <input type="number" step="0.01" class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="alicuota_iva" id="alicuota_iva" required>
                                </div>
                                <div class="mb-4">
                                    <label for="origen_transporte" class="block text-sm font-medium text-gray-700">Origen Transporte</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="origen_transporte" id="origen_transporte" required>
                                        <option value="">Seleccione origen</option>
                                    </select>
                                </div>
                                <div class="mb-4">
                                    <label for="destino_transporte" class="block text-sm font-medium text-gray-700">Destino Transporte</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="destino_transporte" id="destino_transporte" required>
                                        <option value="">Seleccione destino</option>
                                    </select>
                                </div>
                                <div class="mb-4">
                                    <label for="id_remision" class="block text-sm font-medium text-gray-700">Número Guía Remisión</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="id_remision" id="id_remision">
                                        <option value="">Seleccione una remisión</option>
                                    </select>
                                </div>
                                <div class="mb-4">
                                    <label for="patente_vehiculo" class="block text-sm font-medium text-gray-700">Patente Vehículo</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="patente_vehiculo" id="patente_vehiculo">
                                        <option value="">Seleccione una patente</option>
                                    </select>
                                </div>
                                <div class="mb-4">
                                    <label for="nombre_conductor" class="block text-sm font-medium text-gray-700">Nombre Conductor</label>
                                    <select class="mt-1 block w-full rounded-md border-gray-300 shadow-sm p-2" name="nombre_conductor" id="nombre_conductor">
                                        <option value="">Seleccione un conductor</option>
                                    </select>
                                </div>
                            </div>
                            <div class="modal-footer flex justify-end gap-3 mt-6 border-t pt-4">
                                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                                <button type="button" class="btn btn-primary" id="guardarDetalleBtn">Guardar Detalle</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>

            <%-- Modals para mensajes y confirmaciones --%>
            <div class="modal fade" id="customMessageModal" tabindex="-1" aria-labelledby="customMessageModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title" id="customMessageModalLabel">Mensaje</h5>
                            <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                        <div class="modal-body" id="customMessageModalBody"></div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-primary" data-dismiss="modal">Aceptar</button>
                        </div>
                    </div>
                </div>
            </div>

            <div class="modal fade" id="confirmarEliminarModal" tabindex="-1" aria-labelledby="confirmarEliminarModalLabel" aria-hidden="true">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header bg-red-600 text-white p-4 rounded-t-lg">
                            <h5 class="modal-title text-xl font-semibold" id="confirmarEliminarModalLabel">Confirmar Acción</h5>
                            <button type="button" class="close text-white" data-dismiss="modal" aria-label="Cerrar">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                        <div class="modal-body p-6" id="confirmarEliminarModalBody"></div>
                        <div class="modal-footer flex justify-end gap-3 border-t pt-4">
                            <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancelar</button>
                            <button type="button" class="btn btn-danger" id="confirmarAccionBtn">Confirmar</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            // El código Javascript no se ha modificado.
            let currentFacturaId = null;
            let currentFacturaEstado = null;
            let rolUsuarioLogueado = $("#rolUsuario").val();

            $(document).ready(function () {
                rellenarFacturas($('#filtroEstado').val());

                $("#guardarDetalleBtn").click(guardarDetalle);

                $('.modal').on('hidden.bs.modal', function (e) {
                    if ($('.modal.show').length) {
                        $('body').addClass('modal-open');
                    }
                });
            });
            // --- FUNCIONES DE CARGA DE DATOS (SELECTS) ---
            function cargarClientes() {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarClientes'})
                        .done(function (data) {
                            $("#id_cliente").html('<option value="">Seleccione un cliente</option>' + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de clientes.");
                        });
            }

            function cargarCombustibles() {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarCombustibles'})
                        .done(function (data) {
                            $("#tipo_combustible").html('<option value="">Seleccione un tipo</option>' + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de combustibles.");
                        });
            }

            function cargarCiudades(selectorId) {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarCiudades'})
                        .done(function (data) {
                            const label = selectorId === 'origen_transporte' ? 'origen' : 'destino';
                            $("#" + selectorId).html(`<option value="">Seleccione ${label}</option>` + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de ciudades.");
                        });
            }

            function cargarVehiculos() {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarVehiculos'})
                        .done(function (data) {
                            $("#patente_vehiculo").html('<option value="">Seleccione una patente</option>' + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de vehículos.");
                        });
            }

            function cargarPersonales() {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarPersonales'})
                        .done(function (data) {
                            $("#nombre_conductor").html('<option value="">Seleccione un conductor</option>' + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de personales.");
                        });
            }

            function cargarRemisiones() {
                return $.get("../controles/Control_facturacion.jsp", {campo: 'listarRemisiones'})
                        .done(function (data) {
                            $("#id_remision").html('<option value="">Seleccione una remisión</option>' + data);
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar la lista de remisiones.");
                        });
            }

            function obtenerPrecioCombustible() {
                const tipoCombustible = $('#tipo_combustible').val();
                if (tipoCombustible) {
                    $.get("../controles/Control_facturacion.jsp", {campo: 'obtenerPrecioCombustible', tipo_combustible: encodeURIComponent(tipoCombustible)})
                            .done(function (data) {
                                const trimmedData = data.trim();
                                if (!isNaN(parseFloat(trimmedData))) {
                                    $('#precio_unitario').val(parseFloat(trimmedData).toFixed(2));
                                } else {
                                    showCustomAlert("No se pudo obtener el precio para el combustible seleccionado.");
                                    $('#precio_unitario').val('0.00');
                                }
                            })
                            .fail(function () {
                                showCustomAlert("Error de comunicación al obtener el precio del combustible.");
                                $('#precio_unitario').val('0.00');
                            });
                } else {
                    $('#precio_unitario').val('0.00');
                }
            }

            // --- FUNCIONES PRINCIPALES DE FACTURA ---
            function rellenarFacturas(estadoFiltro = 'Todos') {
                $.get("../controles/Control_facturacion.jsp", {
                    campo: 'listar',
                    estado_filtro: estadoFiltro,
                    id_usuario_logueado: $("#idUsuario").val(),
                    rol_usuario_logueado: rolUsuarioLogueado
                }, function (data) {
                    $("#listaFacturas").html(data);
                }).fail(function () {
                    showCustomAlert("Error al cargar las facturas.");
                });
            }

            function crearNuevaFactura() {
                if (!["cajero", "administrador", "gerente"].includes(rolUsuarioLogueado)) {
                    showCustomAlert("No tiene permisos para crear facturas.");
                    return;
                }
                const idUsuarioActual = $("#idUsuario").val();
                $.post('../controles/Control_facturacion.jsp', {campo: 'crearFacturaPendiente', id_usuario: idUsuarioActual})
                        .done(function (response) {
                            const trimmedResponse = response.trim();
                            if (trimmedResponse.startsWith("exito_creado:")) {
                                const newFacturaId = trimmedResponse.split(":")[1];
                                abrirFacturaParaModificar(newFacturaId);
                            } else if (trimmedResponse.startsWith("existe_pendiente:")) {
                                const idFacturaExistente = trimmedResponse.split(":")[1];
                                showCustomAlert("Ya tiene una factura pendiente. Se abrirá para que pueda continuar.");
                                abrirFacturaParaModificar(idFacturaExistente);
                            } else {
                                showCustomAlert("Error al procesar la factura: " + trimmedResponse, "Error");
                            }
                        })
                        .fail(function () {
                            showCustomAlert("Ocurrió un error de comunicación al crear la factura.", "Error de Red");
                        });
            }

            function abrirFacturaParaModificar(idFactura) {
                $.get("../controles/Control_facturacion.jsp", {campo: 'obtenerFacturaPorId', id_factura: idFactura})
                        .done(function (data) {
                            try {
                                const factura = JSON.parse(data.trim());
                                datosModifFactura(
                                        factura.id_factura, factura.numero_factura, factura.fecha_emision, factura.fecha_vencimiento,
                                        factura.id_cliente, factura.id_usuario, factura.metodo_pago, factura.subtotal,
                                        factura.descuento_total, factura.monto_iva, factura.total_pagar, factura.moneda,
                                        factura.estado_factura
                                        );
                            } catch (e) {
                                showCustomAlert("Error al procesar los datos de la factura.");
                            }
                        })
                        .fail(function () {
                            showCustomAlert("Error al cargar los datos de la factura.");
                        });
            }

            function datosModifFactura(idFactura, numeroFactura, fechaEmision, fechaVencimiento, idCliente, idUsuario, metodoPago, subtotal, descuentoTotal, montoIva, totalPagar, moneda, estadoFactura) {
                $("#facturaForm")[0].reset();
                $("#idFactura").val(idFactura);
                $("#numero_factura").val(numeroFactura);
                $("#fecha_emision").val(fechaEmision);
                $("#fecha_vencimiento").val(fechaVencimiento === 'null' ? '' : fechaVencimiento);
                $("#idUsuario").val(idUsuario);
                $("#metodo_pago").val(metodoPago);
                $("#descuento_total").val(parseFloat(descuentoTotal).toFixed(2));
                $("#subtotal").val(parseFloat(subtotal).toFixed(2));
                $("#monto_iva").val(parseFloat(montoIva).toFixed(2));
                $("#total_pagar").val(parseFloat(totalPagar).toFixed(2));

                currentFacturaId = idFactura;
                currentFacturaEstado = estadoFactura;
                $('#facturaModalLabel').text('Factura N° ' + numeroFactura);

                const isEditable = rolUsuarioLogueado !== 'conductor' && estadoFactura !== 'Anulada' && estadoFactura !== 'Finalizada';
                $("#facturaForm :input").prop('disabled', !isEditable);
                $("#btnAgregarDetalle").prop('disabled', !isEditable);
                $("#anularFacturaBtn, #finalizarFacturaBtn").toggle(isEditable);

                $("#numero_factura, #subtotal, #monto_iva, #total_pagar, #moneda").prop('readonly', true).prop('disabled', true).css('background-color', '#e9ecef');

                cargarClientes().done(() => $("#id_cliente").val(idCliente));
                rellenarDetallesFactura(idFactura);
                $('#facturaModal').modal('show');
            }

            function confirmarAnularFactura() {
                showConfirmDialog("¿Está seguro de que desea ANULAR esta factura? Esta acción es irreversible.", function () {
                    actualizarEstadoFactura('anularFactura', currentFacturaId, "Factura anulada exitosamente.");
                });
            }

            function confirmarFinalizarFactura() {
                showConfirmDialog("¿Está seguro de que desea FINALIZAR esta factura?", function () {
                    actualizarEstadoFactura('finalizarFactura', currentFacturaId, "Factura finalizada exitosamente.");
                });
            }

            function actualizarEstadoFactura(operacion, idFactura, mensajeExito) {
                $.post('../controles/Control_facturacion.jsp', {campo: operacion, id_factura: idFactura})
                        .done(function (response) {
                            const trimmedResponse = response.trim();
                            if (trimmedResponse === "exito") {
                                $('#facturaModal').modal('hide');
                                showCustomAlert(mensajeExito);
                                rellenarFacturas($('#filtroEstado').val());
                            } else {
                                showCustomAlert("Error: " + trimmedResponse);
                            }
                        })
                        .fail(function () {
                            showCustomAlert("Ocurrió un error de comunicación.");
                        });
            }

            // --- FUNCIONES DE DETALLES DE FACTURA ---
            function rellenarDetallesFactura(idFactura) {
                if (!idFactura) {
                    $('#listaDetallesFactura').html(`<tr><td colspan="9" class="text-center py-4">Guarde la factura para agregar detalles.</td></tr>`);
                    return;
                }
                $.get("../controles/Control_facturacion.jsp", {campo: 'listarDetalles', id_factura: idFactura}, function (data) {
                    $("#listaDetallesFactura").html(data);
                }).fail(function () {
                    $('#listaDetallesFactura').html(`<tr><td colspan="9" class="text-center py-4 text-red-500">Error al cargar detalles.</td></tr>`);
                });
            }

            function agregarDetalleFactura() {
                $("#detalleForm")[0].reset();
                $("#campoDetalle").val("guardarDetalle");
                $("#idFacturaDetalle").val(currentFacturaId);
                $("#idDetalle").val("");
                $('#detalleFacturaModalLabel').text('Agregar Nuevo Detalle');
                $('#alicuota_iva').val('10.00');
                $('#unidad_medida').val('Litros');
                $("#descripcion_servicio").val("Transporte");

                cargarCombustibles();
                cargarCiudades('origen_transporte');
                cargarCiudades('destino_transporte');
                cargarVehiculos();
                cargarPersonales();
                cargarRemisiones();
                $('#detalleFacturaModal').modal('show');
            }

            function editarDetalleFactura(idDetalle, idFactura, descripcionServicio, tipoCombustible, cantidad, unidadMedida, precioUnitario, alicuotaIva, origenTransporte, destinoTransporte, idRemision, patenteVehiculo, nombreConductor) {
                if (currentFacturaEstado === 'Anulada' || currentFacturaEstado === 'Finalizada') {
                    showCustomAlert("No se pueden editar detalles de una factura " + currentFacturaEstado + ".");
                    return;
                }
                $("#detalleForm")[0].reset();
                $("#campoDetalle").val("modificarDetalle");
                $("#idFacturaDetalle").val(idFactura);
                $("#idDetalle").val(idDetalle);
                $("#descripcion_servicio").val(descripcionServicio);
                $("#cantidad").val(cantidad);
                $("#unidad_medida").val(unidadMedida);
                $("#precio_unitario").val(precioUnitario);
                $("#alicuota_iva").val(alicuotaIva);

                cargarCombustibles().done(() => $("#tipo_combustible").val(tipoCombustible));
                cargarCiudades('origen_transporte').done(() => $("#origen_transporte").val(origenTransporte));
                cargarCiudades('destino_transporte').done(() => $("#destino_transporte").val(destinoTransporte));
                cargarVehiculos().done(() => $("#patente_vehiculo").val(patenteVehiculo));
                cargarPersonales().done(() => $("#nombre_conductor").val(nombreConductor));
                cargarRemisiones().done(() => $("#id_remision").val(idRemision));
                $('#detalleFacturaModalLabel').text('Modificar Detalle');
                $('#detalleFacturaModal').modal('show');
            }

            function guardarDetalle() {
                const formData = $("#detalleForm").serializeArray();
                let dataObj = {};
                formData.forEach(item => dataObj[item.name] = item.value);

                const cantidad = parseFloat(dataObj.cantidad) || 0;
                const precioUnitario = parseFloat(dataObj.precio_unitario) || 0;
                const alicuotaIva = parseFloat(dataObj.alicuota_iva) || 0;

                dataObj.subtotal_item = (cantidad * precioUnitario).toFixed(2);
                dataObj.monto_iva_item = (cantidad * precioUnitario * (alicuotaIva / 100)).toFixed(2);

                $.post('../controles/Control_facturacion.jsp', $.param(dataObj))
                        .done(function (response) {
                            const trimmedResponse = response.trim();
                            if (trimmedResponse === "exito") {
                                showCustomAlert("Detalle guardado exitosamente.");
                                $('#detalleFacturaModal').modal('hide');
                                rellenarDetallesFactura(currentFacturaId);
                                abrirFacturaParaModificar(currentFacturaId); // Recargar totales
                            } else {
                                showCustomAlert("Error: " + trimmedResponse);
                            }
                        })
                        .fail(function () {
                            showCustomAlert("Ocurrió un error de comunicación al guardar el detalle.");
                        });
            }

            function removerDetalleFactura(idDetalle, idFactura) {
                showConfirmDialog("¿Está seguro de que desea eliminar este detalle?", function () {
                    $.post('../controles/Control_facturacion.jsp', {campo: 'eliminarDetalle', id_detalle: idDetalle, id_factura: idFactura})
                            .done(function (response) {
                                const trimmedResponse = response.trim();
                                if (trimmedResponse === "exito") {
                                    showCustomAlert("Detalle eliminado exitosamente.");
                                    rellenarDetallesFactura(idFactura);
                                    abrirFacturaParaModificar(idFactura); // Recargar totales
                                } else {
                                    showCustomAlert("Error: " + trimmedResponse);
                                }
                            })
                            .fail(function () {
                                showCustomAlert("Ocurrió un error de comunicación al eliminar el detalle.");
                            });
                });
            }

            // --- FUNCIONES DE UTILIDAD (MODALES) ---
            function showCustomAlert(message, title = "Mensaje") {
                $('#customMessageModalLabel').text(title);
                $('#customMessageModalBody').html(message);
                $('#customMessageModal').modal('show');
            }

            function showConfirmDialog(message, onConfirm) {
                $('#confirmarEliminarModalBody').html(message);
                $('#confirmarEliminarModal').modal('show');
                $('#confirmarAccionBtn').off('click').on('click', function () {
                    $('#confirmarEliminarModal').modal('hide');
                    if (typeof onConfirm === 'function') {
                        onConfirm();
                    }
                });
            }
        </script>
    </div>
</div>
<%@include file="footer.jsp" %>
</html>