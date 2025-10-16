<!doctype html>
<html lang="es">
    <%@include file="header.jsp" %>
    <style>
        /* Estilo para anular el fondo blanco de adminlte.css en la cabecera de la tabla */
        .table > thead > tr > th {
            background-color: #0EA57B !important;
            color: white !important;
        }
    </style>
    <%
        // Verificar si el usuario ha iniciado sesión.
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return; // Detener la ejecución del JSP
        }

        // Obtener el rol del usuario de la sesión y verificar permisos
        String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
        boolean tieneAcceso = rolUsuarioLogueado != null && (rolUsuarioLogueado.equals("administrador") || rolUsuarioLogueado.equals("gerente"));
        if (!tieneAcceso) {
    %>
    <div class="app-content">
        <div class="container-fluid">
            <div class="text-center mt-5">
                <h3 class="mb-0 text-danger">Acceso Denegado</h3>
                <p>No tiene los permisos necesarios para acceder a esta sección.</p>
            </div>
        </div>
    </div>
    <%
        // Incluir footer y terminar la ejecución
        out.println("</div></main></div>"); // Cierra etiquetas de header si es necesario
    %><%@include file="footer.jsp" %><%
                    out.println("</body></html>");
                    return;
                }
    %>

    <div class="app-content-header">
        <div class="container-fluid">
            <div class="row">
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Usuarios</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#usuarioModal" onclick="nuevoRegistro()">
                    <i class="fas fa-plus-circle me-2"></i>Agregar Usuario
                </button>
                <form action="${pageContext.request.contextPath}/reporteUsuarios" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Nombre</th>
                                <th scope="col">Usuario</th>
                                <th scope="col">Rol</th>
                                <th scope="col">Fecha de Creación</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadousuarios">
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="usuarioModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="usuarioModalLabel">Agregar Usuario</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="nombre" class="form-label">Nombre Completo</label>
                                <input type="text" class="form-control" name="nombre" id="nombre" required>
                            </div>
                            <div class="mb-3">
                                <label for="usuario" class="form-label">Nombre de Usuario</label>
                                <input type="text" class="form-control" name="usuario" id="usuario" required>
                            </div>
                            <div class="mb-3">
                                <label for="contra" class="form-label">Contraseña</label>
                                <input type="password" class="form-control" name="contra" id="contra" placeholder="Dejar en blanco para no cambiar" required>
                            </div>
                            <div class="mb-3">
                                <label for="rol" class="form-label">Rol</label>
                                <select class="form-control" name="rol" id="rol" required>
                                    <option value="">Seleccione un Rol</option>
                                </select>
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

<%@include file="footer.jsp" %>
<script>
    let usuarioModal, infoModal, confirmarModal;

    $(document).ready(function () {
        // Inicializar los modales de Bootstrap 5
        usuarioModal = new bootstrap.Modal(document.getElementById('usuarioModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();

        $('#usuarioModal').on('show.bs.modal', cargarRoles);
        $('#usuarioModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            // Validación del lado del cliente
            if ($("#nombre").val().trim() === '') {
                showInfo("El campo 'Nombre Completo' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#usuario").val().trim() === '') {
                showInfo("El campo 'Nombre de Usuario' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#campo").val() === 'guardar' && $("#contra").val().trim() === '') {
                showInfo("La contraseña es obligatoria para nuevos usuarios.", "Error de Validación");
                return;
            }
            if ($("#rol").val() === '') {
                showInfo("Debe seleccionar un rol.", "Error de Validación");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Usuarios_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    usuarioModal.hide();
                    rellenar();
                    showInfo("Registro guardado exitosamente.", "Éxito");
                } else {
                    // Muestra directamente la respuesta de error del backend
                    showInfo(trimmedResponse, "Error del Servidor");
                }
            }).fail(function () {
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
        $.get("../controles/Usuarios_control.jsp", {campo: 'listar'}, data => $("#listadousuarios").html(data));
    }

    function cargarRoles() {
        $.get("../controles/Usuarios_control.jsp", {campo: 'listarRoles'}, function (data) {
            // Guarda el rol seleccionado antes de recargar
            const selectedRol = $("#rol").val();
            $("#rol").html('<option value="">Seleccione un Rol</option>' + data);
            // Si había un rol seleccionado (en modo edición), lo vuelve a seleccionar
            if (selectedRol) {
                $("#rol").val(selectedRol);
            }
        });
    }

    function datosModif(id, nombre, usuario, rolId) {
        $("#pk").val(id);
        $("#nombre").val(nombre);
        $("#usuario").val(usuario);
        $("#contra").val("");
        $("#contra").prop('required', false);
        $("#rol").val(rolId);
        $("#campo").val("modificar");
        $('#usuarioModalLabel').text('Modificar Usuario');
        usuarioModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $("#contra").prop('required', true);
        $('#usuarioModalLabel').text('Agregar Usuario');
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este usuario?", "Confirmar Eliminación", () => {
            $.post("../controles/Usuarios_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Usuario eliminado exitosamente.", "Éxito");
                } else {
                    showInfo('Error al eliminar el usuario: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
        });
    }
</script>
<%@include file="footer.jsp" %>
</body>
</html>
