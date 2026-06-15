<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
/* Se já existir sessão ativa, não faz sentido mostrar formulário de registo. */
if (session.getAttribute("user_id") != null) {
    response.sendRedirect("index.jsp");
    return;
}

/* Flags de erro para feedback simples no formulário de registo. */
boolean erroCampos = "1".equals(request.getParameter("erro"));
boolean erroUsername = "2".equals(request.getParameter("erro"));
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página de registo -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Registo</title>
    <!-- Folha de estilos partilhada por todo o site -->
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%-- Inclusão do cabeçalho comum a todas as páginas --%>
    <%@ include file="header.html" %>

    <!-- Área principal da página de registo -->
    <main class="page-content">
        <!-- Cartão com formulário de criação de conta -->
        <section class="card">
            <h2>Registo</h2>

            <%-- Mensagem de erro para campos em falta. --%>
            <% if (erroCampos) { %>
                <p class="login-error">Preencha todos os campos.</p>
            <% } %>
            <%-- Mensagem de erro para username já existente. --%>
            <% if (erroUsername) { %>
                <p class="login-error">Username já existe. Escolha outro.</p>
            <% } %>

            <!-- Formulário enviado por POST para o ficheiro de validação -->
            <form method="post" action="<%= request.getContextPath() %>/paginas/validar_registo.jsp" class="form-auth">
                <p>
                    <!-- Campo para nome completo -->
                    <label>Nome</label><br>
                    <input type="text" name="nome" required>
                </p>
                <p>
                    <!-- Campo para username -->
                    <label>Username</label><br>
                    <input type="text" name="username" required>
                </p>
                <p>
                    <!-- Campo para palavra-passe -->
                    <label>Password</label><br>
                    <input type="password" name="password" required>
                </p>
                <p>
                    <!-- Botão de submissão do registo -->
                    <button type="submit">Criar conta</button>
                </p>
            </form>
        </section>
    </main>

    <%-- Inclusão do rodapé comum a todas as páginas --%>
    <%@ include file="footer.html" %>
</body>
</html>
