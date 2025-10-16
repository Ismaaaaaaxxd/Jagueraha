<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="es">
    <%@ include file="header.jsp" %>
    <%
        if (session.getAttribute("idUsuarioLogueado") == null) {
            response.sendRedirect("Login.jsp");
            return;
        }
        String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
        boolean tieneAcceso = rolUsuarioLogueado != null &&
                              (rolUsuarioLogueado.equals("cajero") ||
                               rolUsuarioLogueado.equals("administrador") ||
                               rolUsuarioLogueado.equals("gerente"));
        if (!tieneAcceso) {
    %>
        <div class="app-content"><div class="container-fluid"><div class="text-center mt-5">
            <h3 class="mb-0 text-danger">Acceso Denegado</h3>
            <p>No tiene los permisos necesarios para acceder a esta sección.</p>
        </div></div></div>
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Combustibles</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">
            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#combustibleModal" onclick="nuevoRegistro()">
                    <i class="fas fa-gas-pump me-2"></i>Agregar Combustible
                </button>
                <form action="${pageContext.request.contextPath}/reporteCombustibles" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Precio por Litro (Gs.)</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadocombustibles"></tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="combustibleModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="combustibleModalLabel">Agregar Combustible</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="nombreCombustible" class="form-label">Nombre del Combustible</label>
                                <input type="text" class="form-control" name="nombreCombustible" id="nombreCombustible" required>
                            </div>
                            <div class="mb-3">
                                <label for="precioLitro" class="form-label">Precio por Litro</label>
                                <input type="number" step="1" class="form-control" name="precioLitro" id="precioLitro" required>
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
    let combustibleModal, infoModal, confirmarModal;

    $(document).ready(function () {
        combustibleModal = new bootstrap.Modal(document.getElementById('combustibleModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));
        
        rellenar();
        
        $('#combustibleModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            const nombre = $("#nombreCombustible").val().trim();
            const precio = $("#precioLitro").val().trim();

            if (nombre === '') {
                showInfo("El 'Nombre del Combustible' no puede estar vacío.", "Error de Validación");
                return;
            }
            if (precio === '') {
                showInfo("El 'Precio por Litro' no puede estar vacío.", "Error de Validación");
                return;
            }
            if (isNaN(precio) || parseFloat(precio) < 0) {
                showInfo("El 'Precio por Litro' debe ser un número válido y no negativo.", "Error de Validación");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Combustible_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    combustibleModal.hide();
                    rellenar();
                    showInfo("Registro guardado exitosamente.", "Éxito");
                } else if (trimmedResponse === "nombre_existe") {
                    showInfo("Ya existe un combustible con ese nombre.", "Error");
                } else {
                    showInfo("Respuesta inesperada: " + trimmedResponse, "Error del Servidor");
                }
            }).fail(() => showInfo("Error de comunicación con el servidor.", "Error de Red"));
        });
    });

    function rellenar() {
        $.get("../controles/Combustible_control.jsp", {campo: 'listar'}, data => $("#listadocombustibles").html(data));
    }

    function datosModif(pk, nombreEncoded, precio) {
        $("#pk").val(pk);
        $("#nombreCombustible").val(decodeURIComponent(nombreEncoded));
        $("#precioLitro").val(precio);
        $("#campo").val("modificar");
        $('#combustibleModalLabel').text("Modificar Combustible");
        combustibleModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#combustibleModalLabel').text("Agregar Combustible");
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este combustible?", "Confirmar Eliminación", () => {
            $.post("../controles/Combustible_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Combustible eliminado exitosamente.", "Éxito");
                } else if (trimmedResponse === "combustible_en_uso") {
                    showInfo("Este combustible no se puede eliminar porque tiene registros de cargas asociados.", "Acción Denegada");
                } else {
                    showInfo('Error al eliminar: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación.', "Error de Red"));
        });
    }

    // ==========================================================
    // INICIO DE LAS FUNCIONES JAVASCRIPT FALTANTES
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
    // FIN DE LAS FUNCIONES JAVASCRIPT FALTANTES
    // ==========================================================
</script>

<%@include file="footer.jsp" %>
</body>
</html>