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
            response.sendRedirect("../vista/Login.jsp");
            return;
}

        // Obtener el rol del usuario de la sesión y verificar permisos
        String rolUsuarioLogueado = (String) session.getAttribute("rolUsuarioLogueado");
boolean tieneAcceso = rolUsuarioLogueado != null
                && (rolUsuarioLogueado.equals("administrador")
                || rolUsuarioLogueado.equals("gerente"));
if (!tieneAcceso) {
    %>
    <div class="app-content">
        <div class="container-fluid">
            <div class="text-center mt-5">
                <h3 class="mb-0 text-danger">Acceso Denegado</h3>
                <p>No tiene los permisos necesarios para acceder a la gestión de personal.</p>
            </div>
        
</div>
    </div>
    <%
        // Incluir footer y terminar la ejecución
        out.println("</div></main></div>");
%><%@include file="footer.jsp" %><%
                    out.println("</body></html>");
return;
                }
    %>

    <div class="app-content-header">
        <div class="container-fluid">
            <div class="row">
                <div class="col-sm-6"><h1 class="mb-0" style="font-size: 2.5rem;">Gestión de Personal</h1></div>
            </div>
        </div>
    </div>

    <div class="app-content">
        <div class="container-fluid">

        
    <div class="d-flex justify-content-center align-items-center p-3 gap-3">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#personalModal">
                    <i class="fas fa-user-plus me-2"></i>Agregar Personal
                </button>
                <form action="${pageContext.request.contextPath}/reportePersonales" method="get" target="_blank" class="m-0">
          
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
                                <th scope="col">Cédula</th>
                                <th scope="col">Nombre Completo</th>
     
                           <th scope="col">Cargo</th>
                                <th scope="col">Teléfono</th>
                                <th scope="col">Correo</th>
      
                          <th scope="col">Estado</th>
                                <th scope="col">Fecha de Ingreso</th>
                                <th scope="col">Acciones</th>
     
                       </tr>
                        </thead>
                        <tbody id="listadopersonales">
                        </tbody>
    
                </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="personalModal" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content">
      
              <div class="modal-header bg-success text-white">
                        <h5 class="modal-title" id="personalModalLabel">Agregar Personal</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
       
             <div class="modal-body">
                        <form id="form" name="form" onsubmit="return false;">
                            <input type="hidden" name="campo" id="campo" value="guardar">
                          
  <input type="hidden" name="pk" id="pk" value="">
                            <div class="mb-3">
                                <label for="cedula" class="form-label">Cédula</label>
                               
                                 <input type="number" class="form-control" name="cedula" id="cedula" required min="0" oninput="this.value = this.value.replace(/[^0-9]/g, '');">
                            </div>
                            <div class="mb-3">
                                <label for="nombre" class="form-label">Nombre Completo</label>
  
                              <input type="text" class="form-control" name="nombre" id="nombre" required>
                            </div>
                            <div class="mb-3">
        
                        <label for="cargo" class="form-label">Cargo</label>
                                <select class="form-control" name="cargo" id="cargo" required>
                                    <option value="">Seleccione 
un cargo</option>
                                </select>
                            </div>
                            <div class="mb-3">
          
                                <label for="telefono" class="form-label">Teléfono</label>
                                                       <input type="number" class="form-control" name="telefono" id="telefono" required min="0" oninput="this.value = this.value.replace(/[^0-9]/g, '');">
                            </div>
           
                 <div class="mb-3">
                                <label for="correo" class="form-label">Correo Electrónico</label>
                                <input type="email" class="form-control" name="correo" id="correo" required>
          
                  </div>
                            <div class="mb-3">
                                <label for="estado" class="form-label">Estado</label>
                   
             <select class="form-control" name="estado" id="estado" required>
                                    <option value="Activo">Activo</option>
                                    <option value="Inactivo">Inactivo</option>
         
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
    let personalModal, infoModal, confirmarModal;
$(document).ready(function () {
        personalModal = new bootstrap.Modal(document.getElementById('personalModal'));
        infoModal = new bootstrap.Modal(document.getElementById('infoModal'));
        confirmarModal = new bootstrap.Modal(document.getElementById('confirmarModal'));

        rellenar();

        $('#personalModal').on('show.bs.modal', () => cargarPuestos());
        $('#personalModal').on('hidden.bs.modal', () => nuevoRegistro());

        $('#guardarRegistro').click(function () {
            const correo = $("#correo").val().trim();
          
  // Validaciones del lado del cliente
            if ($("#cedula").val().trim() === '') {
                showInfo("El campo 'Cédula' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#nombre").val().trim() === '') {
        
        showInfo("El campo 'Nombre Completo' no puede estar vacío.", "Error de Validación");
                return;
            }
            if ($("#cargo").val() === '') {
                showInfo("Debe seleccionar un 'Cargo'.", "Error de Validación");
return;
            }
            if ($("#telefono").val().trim() === '') {
                showInfo("El campo 'Teléfono' no puede estar vacío.", "Error de Validación");
return;
            }
            if (correo === '') {
                showInfo("El campo 'Correo Electrónico' no puede estar vacío.", "Error de Validación");
return;
            }
            if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo)) {
                showInfo("Por favor, introduce un correo electrónico válido.", "Error de Validación");
return;
            }

            const datosform = $("#form").serialize();
$.post("../controles/Personales_control.jsp", datosform, function (response) {
                const trimmedResponse = response.trim();

                let userMessage = "";
                switch (trimmedResponse) {
                    case "exito":
                   
     personalModal.hide();
                        rellenar();
                        showInfo("Registro guardado exitosamente.", "Éxito");
                        return;
                    
case "cedula_existe":
                        userMessage = "Ya existe un registro con esa CÉDULA.";
                        break;
                    case "nombre_existe":
                      
  userMessage = "Ya existe un registro con ese NOMBRE.";
                        break;
                    case "telefono_existe":
                        userMessage = "Ya existe un registro con ese TELÉFONO.";
             
           break;
                    case "correo_existe":
                        userMessage = "Ya existe un registro con ese CORREO.";
break;
                    default:
                        userMessage = "Respuesta inesperada del servidor: " + trimmedResponse;
break;
                }
                showInfo(userMessage, "Error del Servidor");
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
        $.get("../controles/Personales_control.jsp", {campo: 'listar'}, data => $("#listadopersonales").html(data));
}

    function cargarPuestos(idPuestoSeleccionado = null) {
        $.get("../controles/Personales_control.jsp", {campo: 'listarPuestos'}, function (data) {
            const selectedCargo = $("#cargo").val();
            $("#cargo").html('<option value="">Seleccione un cargo</option>' + data);
            if (idPuestoSeleccionado) {
                $("#cargo").val(idPuestoSeleccionado);
            }
     
   });
    }

    function datosModif(id, cedula, nombre, cargoId, telefono, correo, estado) {
        $("#pk").val(id);
$("#cedula").val(cedula);
        $("#nombre").val(nombre);
        $("#telefono").val(telefono);
        $("#correo").val(correo);
        $("#estado").val(estado);
        $("#campo").val("modificar");
        $('#personalModalLabel').text('Modificar Personal');
        personalModal.show();
        cargarPuestos(cargoId);
}

    function nuevoRegistro() {
        $("#form")[0].reset();
        $("#campo").val("guardar");
        $("#pk").val("");
        $('#personalModalLabel').text('Agregar Personal');
}

    function dell(id) {
        showConfirm("¿Estás seguro de que deseas eliminar este registro?", "Confirmar Eliminación", () => {
            $.post("../controles/Personales_control.jsp", {campo: 'eliminar', pk: id}, response => {
                const trimmedResponse = response.trim();
                if (trimmedResponse === "exito") {
                
    rellenar();
                    showInfo("Registro eliminado exitosamente.", "Éxito");
                } else {
                    showInfo('Error al eliminar el registro: ' + trimmedResponse, "Error");
                }
           
 }).fail(() => showInfo('Error de comunicación al intentar eliminar.', "Error de Red"));
        });
}
</script>
<%@include file="footer.jsp" %>
</body>
</html>