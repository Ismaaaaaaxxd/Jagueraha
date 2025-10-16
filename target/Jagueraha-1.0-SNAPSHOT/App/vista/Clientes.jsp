<!doctype html>
<html lang="es">
    <%@include file="header.jsp" %>
    <%
        // Verificar si el usuario ha iniciado sesión.
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return;
        }

        // Obtener el rol del usuario de la sesión y verificar permisos
        String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
        boolean tieneAcceso = rolUsuarioLogueado != null
                && (rolUsuarioLogueado.equals("cajero")
                || rolUsuarioLogueado.equals("administrador")
                || rolUsuarioLogueado.equals("gerente"));
        if (!tieneAcceso) {
    %>
        <div class="app-content">
            <div class="container-fluid">
                <div class="text-center mt-5">
                    <h3 class="mb-0 text-danger">Acceso Denegado</h3>
                    <p>No tiene los permisos necesarios para acceder a la gestión de clientes.</p>
                </div>
            </div>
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Clientes</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#clienteModal" onclick="nuevoRegistro()">
                    <i class="fas fa-user-plus me-2"></i>Agregar Cliente
                </button>
                <form action="${pageContext.request.contextPath}/reporteClientes" method="get" target="_blank" class="m-0">
                    <button type="submit" class="btn btn-success    ">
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
                                <th scope="col">Nombre De la Empresa</th>
                                <th scope="col">RUC</th>
                                <th scope="col">Nombre del Contacto</th>
                                <th scope="col">Teléfono</th>
                                <th scope="col">Correo electrónico</th>
                                <th scope="col">Fecha de registro</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadoclientes">
                            </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="clienteModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="clienteModalLabel">Agregar Cliente</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="Empresa" class="form-label">Nombre de la empresa</label>
                                <input type="text" class="form-control" name="Empresa" id="Empresa" required>
                            </div>
                            <div class="mb-3">
                                <label for="RUC" class="form-label">RUC</label>
                                <input type="text" class="form-control" name="RUC" id="RUC" required>
                            </div>
                            <div class="mb-3">
                                <label for="contacto" class="form-label">Nombre del contacto</label>
                                <input type="text" class="form-control" name="contacto" id="contacto" required>
                            </div>
                            <div class="mb-3">
                                <label for="telefono" class="form-label">Teléfono</label>
                                <input type="text" class="form-control" name="telefono" id="telefono" required>
                            </div>
                            <div class="mb-3">
                                <label for="correo" class="form-label">Correo electrónico</label>
                                <input type="email" class="form-control" name="correo" id="correo" required>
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
    let clienteModal, infoModal, confirmarModal;

    $(document).ready(function () {
        clienteModal = new bootstrap.Modal(document.getElementById('clienteModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();
        
        $('#clienteModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            // ===== BLOQUE DE VALIDACIÓN MODIFICADO =====
            if ($("#Empresa").val().trim() === '') {
                showInfo("El campo 'Nombre de la empresa' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#RUC").val().trim() === '') {
                showInfo("El campo 'RUC' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#contacto").val().trim() === '') {
                showInfo("El campo 'Nombre del contacto' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#telefono").val().trim() === '') {
                showInfo("El campo 'Teléfono' no puede estar vacío.", "Error de Validación");
                return;
            }
            const correo = $("#correo").val().trim();
            if (correo === '') {
                showInfo("El campo 'Correo electrónico' no puede estar vacío.", "Error de Validación");
                return;
            }
            if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo)) {
                showInfo("Por favor, introduce un correo electrónico válido.", "Error de Validación");
                return;
            }
            // ===== FIN DEL BLOQUE DE VALIDACIÓN =====

            const datosform = $("#form").serialize();
            $.post("../controles/Clientes_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                let userMessage = "";
                switch(trimmedResponse) {
                    case "exito":
                        clienteModal.hide();
                        rellenar();
                        showInfo("Cliente guardado exitosamente.", "Éxito");
                        return;
                    case "empresa_existe":
                        userMessage = "Ya existe un cliente con ese NOMBRE DE EMPRESA.";
                        break;
                    case "ruc_existe":
                        userMessage = "Ya existe un cliente con ese RUC.";
                        break;
                    case "telefono_existe":
                        userMessage = "Ya existe un cliente con ese NÚMERO DE TELÉFONO.";
                        break;
                    case "correo_existe":
                        userMessage = "Ya existe un cliente con ese CORREO ELECTRÓNICO.";
                        break;
                    default:
                        userMessage = "Respuesta inesperada del servidor: " + trimmedResponse;
                        break;
                }
                showInfo(userMessage, "Error del Servidor");
            }).fail(function() {
                showInfo("Error de comunicación con el servidor.", "Error de Red");
            });
        });
    });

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

    function rellenar() {
        $.get("../controles/Clientes_control.jsp", {campo: 'listar'}, data => $("#listadoclientes").html(data));
    }

    function datosModif(id, empresa, ruc, contacto, telefono, correo) {
        $("#pk").val(id);
        $("#Empresa").val(empresa);
        $("#RUC").val(ruc);
        $("#contacto").val(contacto);
        $("#telefono").val(telefono);
        $("#correo").val(correo);
        $("#campo").val("modificar");
        $('#clienteModalLabel').text('Modificar Cliente');
        clienteModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#clienteModalLabel').text('Agregar Cliente');
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este cliente?", "Confirmar Eliminación", () => {
            $.post("../controles/Clientes_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Cliente eliminado exitosamente.", "Éxito");
                } else {
                    showInfo('Error al eliminar el cliente: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
        });
    }
</script>

<%@include file="footer.jsp" %>
</body>
</html>