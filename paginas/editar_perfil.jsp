<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Garante que só utilizadores autenticados acedem ao perfil. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (Integer) session.getAttribute("user_id");
String mensagem = "";
Connection conn = dbConnect();

/* Atualiza os dados pessoais submetidos pelo utilizador. */
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String nomePost = request.getParameter("nome");
    String emailPost = request.getParameter("email");
    String telefonePost = request.getParameter("telefone");
    String moradaPost = request.getParameter("morada");
    String passwordPost = request.getParameter("password");

    if (nomePost != null && !nomePost.trim().isEmpty()) {
        PreparedStatement psAtualizar;
        if (passwordPost != null && !passwordPost.isEmpty()) {
            psAtualizar = conn.prepareStatement(
                    "UPDATE utilizadores SET nome = ?, email = ?, telefone = ?, morada = ?, password_hash = ? WHERE id = ?"
            );
            psAtualizar.setString(1, nomePost.trim());
            psAtualizar.setString(2, emailPost);
            psAtualizar.setString(3, telefonePost);
            psAtualizar.setString(4, moradaPost);
            psAtualizar.setString(5, sha256(passwordPost));
            psAtualizar.setInt(6, userId);
        } else {
            psAtualizar = conn.prepareStatement(
                    "UPDATE utilizadores SET nome = ?, email = ?, telefone = ?, morada = ? WHERE id = ?"
            );
            psAtualizar.setString(1, nomePost.trim());
            psAtualizar.setString(2, emailPost);
            psAtualizar.setString(3, telefonePost);
            psAtualizar.setString(4, moradaPost);
            psAtualizar.setInt(5, userId);
        }
        psAtualizar.executeUpdate();
        psAtualizar.close();
        session.setAttribute("nome", nomePost.trim());
        mensagem = "Dados atualizados com sucesso.";
    } else {
        mensagem = "O nome é obrigatório.";
    }
}

PreparedStatement ps = conn.prepareStatement(
        "SELECT nome, username, email, telefone, morada, perfil FROM utilizadores WHERE id = ?"
);
ps.setInt(1, userId);
ResultSet rs = ps.executeQuery();
rs.next();
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Editar Perfil</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <h2>Editar Perfil</h2>
            <% if (!mensagem.isEmpty()) { %>
                <p class="login-success"><%= h(mensagem) %></p>
            <% } %>
            <form method="post" class="form-grid">
                <label>Nome
                    <input type="text" name="nome" value="<%= h(rs.getString("nome")) %>" required>
                </label>
                <label>Username
                    <input type="text" value="<%= h(rs.getString("username")) %>" disabled>
                </label>
                <label>Email
                    <input type="email" name="email" value="<%= h(rs.getString("email")) %>">
                </label>
                <label>Telefone
                    <input type="text" name="telefone" value="<%= h(rs.getString("telefone")) %>">
                </label>
                <label class="full-row">Morada
                    <input type="text" name="morada" value="<%= h(rs.getString("morada")) %>">
                </label>
                <label>Nova password
                    <input type="password" name="password" placeholder="Manter se ficar vazio">
                </label>
                <div class="form-actions">
                    <button type="submit">Guardar</button>
                </div>
            </form>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<%
rs.close();
ps.close();
conn.close();
%>
