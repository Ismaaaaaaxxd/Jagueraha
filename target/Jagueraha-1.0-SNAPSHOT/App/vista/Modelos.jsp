<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="es">
    <%@ include file="header.jsp" %>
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
                <p>No tiene los permisos necesarios para acceder a la gestión de modelos.</p>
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Modelos</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#modeloModal" onclick="nuevoRegistro()">
                    <i class="fas fa-car me-2"></i>Agregar Modelo
                </button>
                <form action="${pageContext.request.contextPath}/reporteModelo" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Modelo</th>
                                <th scope="col">Cantidad de Puertas</th>
                                <th scope="col">Cantidad de Plazas</th>
                                <th scope="col">Marca</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadomodelo">
                            </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="modeloModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="modeloModalLabel">Agregar Modelo</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="nombre" class="form-label">Nombre del modelo</label>
                                <input type="text" class="form-control" name="nombre" id="nombre" required>
                            </div>
                            <div class="mb-3">
                                <label for="puerta" class="form-label">Cantidad de puertas</label>
                                <input type="number" class="form-control" name="puerta" id="puerta" required>
                            </div>
                            <div class="mb-3">
                                <label for="plaza" class="form-label">Cantidad de plazas</label>
                                <input type="number" class="form-control" name="plaza" id="plaza" required>
                            </div>
                            <div class="mb-3">
                                <label for="marca" class="form-label">Marca</label>
                                <select class="form-control" name="marca" id="marca" required>
                                    <option value="">Seleccione una marca</option>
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

<script>
    let modeloModal, infoModal, confirmarModal;

    $(document).ready(function () {
        modeloModal = new bootstrap.Modal(document.getElementById('modeloModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();
        
        $('#modeloModal').on('show.bs.modal', cargarMarcas);
        $('#modeloModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            if ($("#nombre").val().trim() === '') {
                showInfo("El 'Nombre del modelo' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#puerta").val().trim() === '' || isNaN($("#puerta").val())) {
                showInfo("El campo 'Cantidad de puertas' debe ser un número válido.", "Error de Validación");
                return;
            }
            if ($("#plaza").val().trim() === '' || isNaN($("#plaza").val())) {
                showInfo("El campo 'Cantidad de plazas' debe ser un número válido.", "Error de Validación");
                return;
            }
            if ($("#marca").val() === '') {
                showInfo("Debe seleccionar una 'Marca'.", "Error de Validación");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Modelos_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                let userMessage = "";
                switch(trimmedResponse) {
                    case "exito":
                        modeloModal.hide();
                        rellenar();
                        showInfo("Modelo guardado exitosamente.", "Éxito");
                        return;
                    case "modelo_existe":
                        userMessage = "Ya existe un modelo con ese nombre para la marca seleccionada.";
                        break;
                    case "campos_vacios":
                        userMessage = "Todos los campos son obligatorios.";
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
        $.get("../controles/Modelos_control.jsp", {campo: 'listar'}, data => $("#listadomodelo").html(data));
    }

    function cargarMarcas(idMarcaSeleccionada = null) {
        $.get("../controles/Modelos_control.jsp", {campo: 'listarMarcas'}, function (data) {
            const selectedMarca = $("#marca").val();
            $("#marca").html('<option value="">Seleccione una marca</option>' + data);
            if(idMarcaSeleccionada) {
                $("#marca").val(idMarcaSeleccionada);
            }
        });
    }

    function datosModif(id, nombre, puerta, plaza, marcaId) {
        $("#pk").val(id);
        $("#nombre").val(nombre);
        $("#puerta").val(puerta);
        $("#plaza").val(plaza);
        $("#campo").val("modificar");
        $('#modeloModalLabel').text('Modificar Modelo');
        modeloModal.show();
        cargarMarcas(marcaId);
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#modeloModalLabel').text('Agregar Modelo');
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este modelo?", "Confirmar Eliminación", () => {
            $.post("../controles/Modelos_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Modelo eliminado exitosamente.", "Éxito");
                } else if(trimmedResponse === "modelo_con_vehiculos"){
                    showInfo("Este modelo no se puede eliminar porque está asociado a uno o más vehículos.", "Acción Denegada");
                } else {
                    showInfo('Error al eliminar el modelo: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
        });
    }
</script>

<%@include file="footer.jsp" %>
</body>
</html>