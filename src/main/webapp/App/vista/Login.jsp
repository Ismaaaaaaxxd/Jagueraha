<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Iniciar Sesión</title>
    <!-- CDN de Tailwind CSS para estilos -->
    <script src="https://cdn.tailwindcss.com"></script>
    <!-- Font Awesome para íconos -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f3f4f6; /* Fondo gris claro */
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .login-container {
            background-color: #ffffff;
            padding: 2.5rem;
            border-radius: 0.75rem; /* rounded-lg */
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); /* shadow-xl */
            width: 100%;
            max-width: 400px;
        }
        .form-input {
            padding: 0.75rem 1rem;
            border-radius: 0.5rem;
            border: 1px solid #d1d5db; /* border-gray-300 */
            width: 100%;
            box-sizing: border-box; /* Asegura que padding no aumente el ancho */
        }
        .btn-primary {
            background-color: #0EA57B; /* Color principal */
            color: white;
            padding: 0.75rem 1.5rem;
            border-radius: 0.5rem;
            font-weight: 600;
            transition: background-color 0.2s ease-in-out;
            width: 100%;
            border: none;
        }
        .btn-primary:hover {
            background-color: #0c8a66; /* Tono más oscuro al pasar el mouse */
        }
        .alert-message {
            background-color: #fee2e2; /* bg-red-100 */
            color: #ef4444; /* text-red-600 */
            padding: 0.75rem;
            border-radius: 0.5rem;
            margin-bottom: 1rem;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h2 class="text-2xl font-bold text-center text-gray-800 mb-6">Iniciar Sesión</h2>
        <% 
            String error = request.getParameter("error");
            if (error != null && !error.isEmpty()) {
        %>
            <div class="alert-message mb-4">
                <%= error %>
            </div>
        <%
            }
        %>
        <form action="../controles/Control_login.jsp" method="post" class="space-y-4">
            <div>
                <label for="usuario" class="block text-sm font-medium text-gray-700 mb-1">Usuario</label>
                <input type="text" id="usuario" name="usuario" class="form-input" required autofocus>
            </div>
            <div>
                <label for="contrasena" class="block text-sm font-medium text-gray-700 mb-1">Contraseña</label>
                <input type="password" id="contrasena" name="contrasena" class="form-input" required>
            </div>
            <div>
                <button type="submit" class="btn-primary">Entrar</button>
            </div>
        </form>
    </div>
</body>
</html>