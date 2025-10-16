<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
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
                    <p>No tiene los permisos necesarios para acceder a la gestión de marcas.</p>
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
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Marcas</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

            <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#marcaModal" onclick="nuevoRegistro()">
                    <i class="fas fa-plus-circle me-2"></i>Agregar Marca
                </button>
                <form action="${pageContext.request.contextPath}/reporteMarcas" method="get" target="_blank" class="m-0">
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
                                <th scope="col">Nombre de la Marca</th>
                                <th scope="col">Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="listadomarcas">
                            </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="marcaModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
                    <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="marcaModalLabel">Agregar Marca</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <form id="form" name="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                            <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="marca" class="form-label">Nombre de la marca</label>
                                <input type="text" class="form-control" name="marca" id="marca" required>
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
    let marcaModal, infoModal, confirmarModal;

    $(document).ready(function () {
        marcaModal = new bootstrap.Modal(document.getElementById('marcaModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();
        
        $('#marcaModal').on('hidden.bs.modal', nuevoRegistro);

        $('#guardarRegistro').click(function () {
            if ($("#marca").val().trim() === '') {
                showInfo("El nombre de la marca no puede estar vacío.", "Error de Validación");
                return;
            }

            const datosform = $("#form").serialize();
            $.post("../controles/Marca_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();
                let userMessage = "";
                switch(trimmedResponse) {
                    case "exito":
                        marcaModal.hide();
                        rellenar();
                        showInfo("Marca guardada exitosamente.", "Éxito");
                        return;
                    case "marca_existe":
                        userMessage = "Ya existe una marca con ese nombre.";
                        break;
                    case "campos_vacios":
                        userMessage = "El nombre de la marca no puede estar vacío.";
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
        $.get("../controles/Marca_control.jsp", {campo: 'listar'}, data => $("#listadomarcas").html(data));
    }

    function datosModif(id, nombreMarca) {
        $("#pk").val(id);
        $("#marca").val(nombreMarca);
        $("#campo").val("modificar");
        $('#marcaModalLabel').text('Modificar Marca');
        marcaModal.show();
    }

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#marcaModalLabel').text('Agregar Marca');
    }

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar esta marca?", "Confirmar Eliminación", () => {
            $.post("../controles/Marca_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                    rellenar();
                    showInfo("Marca eliminada exitosamente.", "Éxito");
                } else if (trimmedResponse === "marca_con_modelos") {
                    showInfo("No se puede eliminar la marca porque tiene modelos de vehículos asociados.", "Acción denegada");
                } else {
                    showInfo('Error al eliminar la marca: ' + trimmedResponse, "Error");
                }
            }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
        });
    }
</script>

<%@include file="footer.jsp" %>
</body>
</html>