<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
/* Garante que só utilizadores autenticados acedem a esta página. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

/* Lê dados básicos da sessão para apresentar ao utilizador. */
String nome = (String) session.getAttribute("nome");
String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Editar Perfil</title>
    <link rel="stylesheet" href="style.css?v=20260425f">
</head>
<body>
    <%-- Inclusão do cabeçalho comum --%>
    <%@ include file="header.html" %>

    <!-- Conteúdo principal de edição de perfil -->
    <main class="page-content">
        <section class="card">
            <h2>Editar Perfil</h2>
            <p>Nome atual: <%= nome %></p>
            <p>Username atual: <%= username %></p>
            <p>Área de edição em construção.</p>
        </section>
    </main>

    <%-- Inclusão do rodapé comum --%>
    <%@ include file="footer.html" %>
</body>
</html>
