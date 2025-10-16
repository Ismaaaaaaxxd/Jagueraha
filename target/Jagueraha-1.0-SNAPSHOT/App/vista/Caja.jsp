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
        boolean tieneAcceso = rolUsuarioLogueado != null && (rolUsuarioLogueado.equals("cajero") || rolUsuarioLogueado.equals("administrador") || rolUsuarioLogueado.equals("gerente"));
        if (!tieneAcceso) {
    %>
    <div class="app-content-header"><div class="container-fluid text-center"><h3 class="mb-0 text-danger">Acceso Denegado</h3><p>No tiene los permisos necesarios para acceder a la gestión de caja.</p></div></div></div></main></div><%@include file="footer.jsp" %></body></html>
    <%
            return;
        }
    %>

<div id="vistaCajaCerrada" style="display: none;">
    <div class="app-content-header"><div class="container-fluid"><div class="row"><div class="col-sm-6"><h3 class="mb-0">Gestión de Caja</h3></div></div></div></div>
    <div class="app-content">
        <div class="container mx-auto bg-white shadow-xl rounded-lg p-8 mt-5 text-center">
            <h4 class="mb-4">La caja se encuentra actualmente cerrada.</h4>
            <p class="text-muted mb-4">Para comenzar a registrar movimientos, primero debe abrir la caja con un saldo inicial.</p>
            <div class="mb-4 pt-3 border-top">
 
                <p class="text-muted mb-1">Monto del último cierre:</p>
                <h4 id="montoUltimoCierre" class="font-weight-bold" style="font-size: 1.8rem;">--</h4>
            </div>
            <button type="button" class="btn btn-primary btn-lg" onclick="abrirModalApertura()"><i class="fas fa-lock-open me-2"></i>Abrir Caja</button>
        </div>
    </div>
</div>

<div id="vistaCajaAbierta" style="display: none;">
    <div class="app-content-header"><div class="container-fluid"><div class="row"><div class="col-sm-6"><h3 class="mb-0">Gestión de Caja 
(Sesión Abierta)</h3></div></div></div></div>
    <div class="app-content">
        <style>.summary-card{
            background-color:#f8f9fa;
            border-left:5px solid #0EA57B;
            padding:1.5rem;
            border-radius:8px;
            box-shadow:0 2px 4px rgba(0,0,0,.05)
        }
        .summary-title{
            font-size:1.5rem;
            font-weight:600;
            color:#343a40
        }
        .summary-value{
            font-size:2.2rem;
            font-weight:700;
            color:#0EA57B
        }
        .desglose-item{
            display:flex;
            justify-content:space-between;
            padding:.5rem 0;
            border-bottom:1px solid #e9ecef
        }
        .modal-header-custom-color{
            background-color:#0EA57B;
            color:#fff
        }
        .table-custom th{
            background-color:#f9fafb
        }</style>
        <div class="container mx-auto bg-white shadow-xl rounded-lg p-8 mt-5">
            <div class="row mb-5 justify-content-center">
                <div class="col-md-8 mb-4"><div class="summary-card h-100"><h4 class="summary-title text-center">Saldo Actual en Efectivo</h4><p id="saldoTotalEfectivo" class="summary-value text-center">0.00 Gs.</p><small class="text-muted d-block text-center">Este es el total de efectivo 
que debería haber en la sesión actual.</small></div></div>
            </div>
            <div class="d-flex justify-content-center mb-4"><button type="button" class="btn btn-success me-3" onclick="abrirModalMovimiento()"><i class="fas fa-plus-circle me-2"></i>Registrar Movimiento</button><button type="button" class="btn btn-danger" onclick="abrirModalArqueo()"><i class="fas fa-calculator me-2"></i>Cerrar Caja y Realizar Arqueo</button></div>
            <h4 class="text-lg font-semibold text-gray-800 mb-4 mt-6">Historial de 
Movimientos de la Sesión</h4>
            <div class="overflow-x-auto"><table class="table table-hover table-custom min-w-full"><thead><tr><th>Hora</th><th>Tipo</th><th>Descripción</th><th>Método Pago</th><th>Monto</th><th>Usuario</th><th>Acciones</th></tr></thead><tbody id="listaMovimientosHoy"></tbody></table></div>
        </div>
    </div>
</div>

<div class="modal fade" id="aperturaModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content"><div class="modal-header modal-header-custom-color"><h5 class="modal-title">Abrir Caja</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div><div class="modal-body"><form id="formApertura"><input type="hidden" name="campo" value="abrirCaja"><input type="hidden" name="id_usuario_apertura" value="<%= session.getAttribute("idUsuarioLogueado")%>"><div class="mb-3"><label for="saldo_inicial" class="form-label"><strong>Ingrese el saldo inicial en efectivo:</strong></label><input type="number" step="0.01" class="form-control" id="saldo_inicial" name="saldo_inicial" required></div></form></div><div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button><button type="button" class="btn btn-primary" onclick="abrirCaja()">Confirmar Apertura</button></div></div></div></div>
<div class="modal fade" id="movimientoModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content"><div class="modal-header modal-header-custom-color"><h5 class="modal-title">Registrar Nuevo Movimiento</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div><div class="modal-body"><form id="formMovimiento"><input type="hidden" name="campo" value="agregarMovimiento"><input 
type="hidden" name="id_usuario_registro" value="<%= session.getAttribute("idUsuarioLogueado")%>"><div class="mb-3"><label class="form-label">Tipo de Movimiento</label><select class="form-select" name="tipo_movimiento" required><option value="INGRESO">INGRESO</option><option value="EGRESO">EGRESO</option><option value="VENTA">VENTA</option><option value="GASTO">GASTO</option></select></div><div class="mb-3"><label class="form-label">Método de Pago</label><select class="form-select" name="metodo_pago" required><option value="Efectivo">Efectivo</option><option value="Tarjeta de Débito">Tarjeta de Débito</option><option value="Tarjeta de Crédito">Tarjeta de Crédito</option><option value="Transferencia">Transferencia</option><option value="Cheque">Cheque</option></select></div><div class="mb-3"><label class="form-label">Descripción</label><input type="text" class="form-control" name="descripcion" required></div><div class="mb-3"><label class="form-label">Monto</label><input type="number" step="0.01" class="form-control" name="monto" required></div></form></div><div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button><button type="button" class="btn btn-primary" onclick="guardarMovimiento()">Guardar</button></div></div></div></div>
<div class="modal fade" id="arqueoModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content"><div class="modal-header modal-header-custom-color"><h5 class="modal-title">Cierre y Arqueo de Caja</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div><div class="modal-body"><p>El sistema calcula que debería haber el siguiente monto en efectivo en esta sesión:</p><h3 id="saldoSistemaArqueo" class="text-center font-weight-bold my-3">0.00 Gs.</h3><form id="formArqueo"><input type="hidden" name="campo" value="realizarArqueo"><input type="hidden" name="id_usuario_arqueo" value="<%= session.getAttribute("idUsuarioLogueado")%>"><div 
class="mb-3"><label for="saldo_contado_efectivo" class="form-label"><strong>Ingrese el monto TOTAL contado en efectivo:</strong></label><input type="number" step="0.01" class="form-control" id="saldo_contado_efectivo" name="saldo_contado_efectivo" required></div></form></div><div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button><button type="button" class="btn btn-danger" onclick="realizarArqueo()">Confirmar Cierre</button></div></div></div></div>
<div class="modal fade" id="customMessageModal" tabindex="-1"><div class="modal-dialog modal-dialog-centered"><div class="modal-content"><div class="modal-header modal-header-custom-color"><h5 class="modal-title" id="customMessageModalLabel">Mensaje</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div><div class="modal-body" id="customMessageModalBody"></div><div class="modal-footer"><button type="button" class="btn btn-primary" data-bs-dismiss="modal">Aceptar</button></div></div></div></div>
<div class="modal fade" id="confirmarEliminarModal" tabindex="-1"><div class="modal-dialog"><div class="modal-content"><div class="modal-header bg-danger text-white"><h5 class="modal-title">Confirmar Eliminación</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div><div class="modal-body">¿Estás seguro de que deseas eliminar este movimiento?
Esta acción es irreversible.</div><div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button><button type="button" class="btn btn-danger" id="confirmarEliminarBtn">Confirmar</button></div></div></div></div>

<script>
    let movimientoModal, arqueoModal, customMessageModal, confirmarEliminarModal, aperturaModal, idMovimientoAEliminar = null;
    document.addEventListener("DOMContentLoaded", function () {
        movimientoModal = new bootstrap.Modal(document.getElementById('movimientoModal'));
        arqueoModal = new bootstrap.Modal(document.getElementById('arqueoModal'));
        customMessageModal = new bootstrap.Modal(document.getElementById('customMessageModal'));
        confirmarEliminarModal = new bootstrap.Modal(document.getElementById('confirmarEliminarModal'));
        aperturaModal = new bootstrap.Modal(document.getElementById('aperturaModal'));
        verificarEstadoCaja();
        document.getElementById("confirmarEliminarBtn").addEventListener("click", () => {
            if (idMovimientoAEliminar)
          
                eliminarMovimiento(idMovimientoAEliminar);
        });
    });
    function verificarEstadoCaja() {
        fetch("../controles/Control_caja.jsp?campo=verificarEstado").then(r => r.json()).then(data => {
            const vistaAbierta = document.getElementById('vistaCajaAbierta'), vistaCerrada = document.getElementById('vistaCajaCerrada');
            if (data.estado === 'ABIERTA') {
                vistaAbierta.style.display = 'block';
                vistaCerrada.style.display = 'none';
                
                actualizarEstadoCaja();
                listarMovimientosHoy();
            } else {
                vistaAbierta.style.display = 'none';
                vistaCerrada.style.display = 'block';
                const montoEl = document.getElementById('montoUltimoCierre');
               
                if (data.ultimoCierre !== undefined) {
                    const formatter = new Intl.NumberFormat('es-PY', {style: 'currency', currency: 'PYG'});
                    montoEl.textContent = formatter.format(data.ultimoCierre);
                } else {
                    montoEl.textContent = "No hay cierres registrados";
                }
            }
        }).catch(err => showCustomAlert("Error al verificar el estado de la caja: " + err, "Error de Red"));
    }

    function abrirModalApertura() {
        document.getElementById('formApertura').reset();
        aperturaModal.show();
    }

    function abrirCaja() {
        const form = document.getElementById('formApertura');
        if (!form.checkValidity() || !document.getElementById('saldo_inicial').value)
            return showCustomAlert("Por favor, ingrese un saldo inicial válido.", "Dato Requerido");
        fetch("../controles/Control_caja.jsp", {method: 'POST', body: new URLSearchParams(new FormData(form))}).then(r => r.text()).then(text => {
            if (text.trim() === 'exito') {
                aperturaModal.hide();
                showCustomAlert("Caja abierta exitosamente.", "Éxito");
                verificarEstadoCaja();
            } else
          
                showCustomAlert("Error al abrir la caja: " + text, "Error");
        }).catch(err => showCustomAlert("Error de comunicación con el servidor.", "Error de Red"));
    }

    function actualizarEstadoCaja() {
        fetch("../controles/Control_caja.jsp?campo=obtenerEstadoCaja")
                .then(response => {
                    if (!response.ok) {
                        throw new Error("Respuesta del servidor no fue exitosa: " + response.status);
            
                    }
                    return response.json();
                })
                .then(data => {
                    if (data.error) {
                        return showCustomAlert(data.error, "Atención");
   
                    }

                    try {
                        const formatter = new Intl.NumberFormat('es-PY', {style: 'currency', currency: 'PYG'});
                        document.getElementById('saldoTotalEfectivo').textContent = formatter.format(data.saldo_total_efectivo || 0);
                    } catch (formatError) {
                        console.error("Error al dar formato a los números:", formatError);
                        showCustomAlert("Hubo un error al procesar los montos de la caja.", "Error de Formato");
                    }

                }).catch(error => {
            console.error("Error en la solicitud fetch:", error);
            showCustomAlert("No se pudo cargar el estado de la caja. Verifique la consola para más detalles.", "Error de Red");
        });
    }

    function listarMovimientosHoy() {
        fetch("../controles/Control_caja.jsp?campo=listarMovimientosHoy").then(r => r.text()).then(data => {
            document.getElementById('listaMovimientosHoy').innerHTML = data;
        });
    }

    function abrirModalMovimiento() {
        document.getElementById('formMovimiento').reset();
        movimientoModal.show();
    }

    function guardarMovimiento() {
        fetch("../controles/Control_caja.jsp", {method: 'POST', body: new URLSearchParams(new FormData(document.getElementById('formMovimiento')))}).then(r => r.text()).then(text => {
            if (text.trim() === 'exito') {
                movimientoModal.hide();
                showCustomAlert("Movimiento guardado exitosamente.", "Éxito");
                actualizarEstadoCaja();
         
                listarMovimientosHoy();
            } else
                showCustomAlert("Error al guardar: " + text, "Error del Servidor");
        }).catch(error => showCustomAlert("Error de comunicación.", "Error de Red"));
    }

    function abrirModalArqueo() {
        document.getElementById('saldoSistemaArqueo').textContent = document.getElementById('saldoTotalEfectivo').textContent;
        document.getElementById('formArqueo').reset();
        arqueoModal.show();
    }

    function realizarArqueo() {
        if (!document.getElementById('saldo_contado_efectivo').value)
            return showCustomAlert("Por favor, ingrese el monto contado en efectivo.", "Campo Requerido");
        fetch("../controles/Control_caja.jsp", {method: 'POST', body: new URLSearchParams(new FormData(document.getElementById('formArqueo')))}).then(r => r.json()).then(res => {
            if (res.status === 'exito') {
                arqueoModal.hide();
                const formatter = new Intl.NumberFormat('es-PY', {style: 'currency', currency: 'PYG'});
                let desglose = '<hr><p class="text-start"><strong>Desglose de Ingresos:</strong></p><ul class="list-unstyled text-start">';
          
                if (res.ingresos_desglose && Object.keys(res.ingresos_desglose).length > 0) {
                    for (const [metodo, valor] of Object.entries(res.ingresos_desglose))
                        desglose += `<li>${metodo}: ${formatter.format(valor)}</li>`;
                } else
                   
                    desglose += '<li>No se registraron ingresos.</li>';
                desglose += '</ul>';
                const difClass = res.diferencia == 0 ? 'text-success' : 'text-danger';
                showCustomAlert(`<strong>Cierre Exitoso</strong><br><br>Saldo Sistema: ${formatter.format(res.saldoSistema)}<br>Saldo Contado: ${formatter.format(res.saldoContado)}<br><strong class="${difClass}">Diferencia: ${formatter.format(res.diferencia)}</strong>${desglose}`, "Resultado del Cierre");
                verificarEstadoCaja();
            } else
                showCustomAlert("Error al cerrar la caja: " + (res.message || "Respuesta desconocida."), "Error");
        }).catch(error => showCustomAlert("Error de comunicación con el servidor.", "Error de Red"));
    }

    function confirmarEliminarMovimiento(id) {
        idMovimientoAEliminar = id;
        confirmarEliminarModal.show();
    }

    function eliminarMovimiento(id) {
        fetch("../controles/Control_caja.jsp", {method: 'POST', body: new URLSearchParams({campo: 'eliminarMovimiento', id_movimiento: id})}).then(r => r.text()).then(text => {
            if (text.trim() === 'exito') {
                showCustomAlert("Movimiento eliminado.", "Éxito");
                actualizarEstadoCaja();
                listarMovimientosHoy();
        
            } else
                showCustomAlert("Error al eliminar: " + text, "Error");
        }).finally(() => {
            idMovimientoAEliminar = null;
            confirmarEliminarModal.hide();
        });
    }

    function showCustomAlert(message, title = "Mensaje") {
        document.getElementById('customMessageModalLabel').textContent = title;
        document.getElementById('customMessageModalBody').innerHTML = message;
        customMessageModal.show();
    }
</script>

<%@include file="footer.jsp" %>
</html>