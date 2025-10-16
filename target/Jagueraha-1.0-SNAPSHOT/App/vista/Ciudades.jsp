<!doctype html>
<html lang="es">
    <%@ include file="header.jsp" %>
    <%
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Ciudades</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">
        
            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#ciudadModal" onclick="nuevoRegistro()">
                    <i class="fas fa-plus-circle me-2"></i>Agregar Ciudad
                </button>
                <form action="${pageContext.request.contextPath}/reporteCiudades" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadociudades">
                            </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="ciudadModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="ciudadModalLabel">Agregar Ciudad</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="ciudad" class="form-label">Nombre de la Ciudad</label>
                                <input type="text" class="form-control" name="ciudad" id="ciudad" required>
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
        let ciudadModal, infoModal, confirmarModal;

        $(document).ready(function () {
            ciudadModal = new bootstrap.Modal(document.getElementById('ciudadModal'));
            infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
            confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));
            
            rellenar();

            $('#guardarRegistro').click(function () {
                const ciudad = $("#ciudad").val().trim();
                const regex = /^[a-zA-Z\s.,áéíóúÁÉÍÓÚñÑ-]+$/;

                if (ciudad === '') {
                    showInfo("El nombre de la ciudad no puede estar vacío.", "Error de Validación");
                    return;
                }
                if (!regex.test(ciudad)) {
                    showInfo("El nombre de la ciudad contiene caracteres inválidos.", "Error de Validación");
                    return;
                }

                const datosform = $("#form").serialize();
                $.post("../controles/Control_ciudades.jsp", datosform, function (response) {
                    const trimmedResponse = response.trim();
                    switch (trimmedResponse) {
                        case "exito":
                            ciudadModal.hide();
                            rellenar();
                            showInfo("Registro guardado exitosamente.", "Éxito");
                            break;
                        case "ciudad_existe":
                            showInfo("Ya existe una ciudad con ese nombre.", "Error de Duplicado");
                            break;
                        case "nombre_vacio":
                            showInfo("El nombre de la ciudad no puede estar vacío.", "Error de Validación");
                            break;
                        default:
                            showInfo("Respuesta inesperada del servidor: " + trimmedResponse, "Error");
                            break;
                    }
                }).fail(function() {
                    showInfo("Error de comunicación con el servidor.", "Error de Red");
                });
            });

            $('#ciudadModal').on('hidden.bs.modal', nuevoRegistro);
        });

        function rellenar() {
            $.get("../controles/Control_ciudades.jsp", {campo: 'listar'}, data => $("#listadociudades").html(data));
        }

        function datosModif(id, nombre) {
            $("#pk").val(id);
            $("#ciudad").val(nombre);
            $("#campo").val("modificar");
            $('#ciudadModalLabel').text('Modificar Ciudad');
            ciudadModal.show();
        }

        function nuevoRegistro() {
            $("#form")[0].reset();
            $("#campo").val("guardar");
            $("#pk").val("");
            $('#ciudadModalLabel').text('Agregar Ciudad');
        }

        function dell(id) {
            showConfirm("¿Estás seguro de que deseas eliminar esta ciudad?", "Confirmar Eliminación", () => {
                $.post("../controles/Control_ciudades.jsp", {campo: 'eliminar', pk: id}, response => {
                    const trimmedResponse = response.trim();
                    if (trimmedResponse === "exito") {
                        rellenar();
                        showInfo("Ciudad eliminada exitosamente.", "Éxito");
                    } else if (trimmedResponse === "ciudad_en_uso") {
                        showInfo("No se puede eliminar la ciudad porque está siendo utilizada por otros registros (ej. personal).", "Acción Denegada");
                    } else {
                        showInfo('Error al eliminar la ciudad: ' + trimmedResponse, "Error");
                    }
                }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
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
</html>