<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
/* Flag usada para mostrar mensagem de erro após tentativa de login inválida. */
boolean mostrarErro = "1".equals(request.getParameter("erro"));
/* Flag usada para mostrar confirmação após registo concluído com sucesso. */
boolean mostrarRegistoSucesso = "1".equals(request.getParameter("registo"));
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página de autenticação -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Login</title>
    <!-- Folha de estilos partilhada por todo o site -->
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%-- Inclusão do cabeçalho comum a todas as páginas --%>
    <%@ include file="header.html" %>

    <!-- Área principal da página de login -->
    <main class="page-content">
        <!-- Cartão com formulário de autenticação -->
        <section class="card">
            <h2>Login</h2>

            <%-- Mensagem apresentada quando as credenciais são inválidas. --%>
            <% if (mostrarErro) { %>
                <p class="login-error">Credenciais inválidas. Tente novamente.</p>
            <% } %>
            <%-- Mensagem apresentada quando o registo foi criado com sucesso. --%>
            <% if (mostrarRegistoSucesso) { %>
                <p class="login-success">Registo criado com sucesso. Faça login.</p>
            <% } %>

            <!-- Formulário enviado por POST para o ficheiro de validação -->
            <form method="post" action="<%= request.getContextPath() %>/paginas/validar_login.jsp" class="form-auth">
                <p>
                    <!-- Campo para nome de utilizador -->
                    <label>Username</label><br>
                    <input type="text" name="username" required>
                </p>
                <p>
                    <!-- Campo para palavra-passe -->
                    <label>Password</label><br>
                    <input type="password" name="password" required>
                </p>
                <p>
                    <!-- Botão de submissão do formulário -->
                    <button type="submit">Entrar</button>
                </p>
            </form>
        </section>
    </main>

    <%-- Inclusão do rodapé comum a todas as páginas --%>
    <%@ include file="footer.html" %>
</body>
</html>
