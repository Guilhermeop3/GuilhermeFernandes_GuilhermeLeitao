<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Gestão de utilizadores reservada a administradores. */
if (session.getAttribute("user_id") == null || !"ADMIN".equals(session.getAttribute("perfil"))) {
    response.sendRedirect("login.jsp");
    return;
}
Connection conn = dbConnect();
String mensagem = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String acao = request.getParameter("acao");
    int id = inteiro(request.getParameter("id"), 0);
    if ("guardar".equals(acao)) {
        String password = request.getParameter("password");
        if (id > 0) {
            PreparedStatement ps = conn.prepareStatement("UPDATE utilizadores SET nome=?, email=?, telefone=?, morada=?, perfil=? WHERE id=?");
            ps.setString(1, request.getParameter("nome")); ps.setString(2, request.getParameter("email")); ps.setString(3, request.getParameter("telefone")); ps.setString(4, request.getParameter("morada")); ps.setString(5, request.getParameter("perfil")); ps.setInt(6, id);
            ps.executeUpdate(); ps.close();
            if (password != null && !password.isEmpty()) {
                PreparedStatement psPass = conn.prepareStatement("UPDATE utilizadores SET password_hash=? WHERE id=?");
                psPass.setString(1, sha256(password)); psPass.setInt(2, id); psPass.executeUpdate(); psPass.close();
            }
        } else {
            PreparedStatement ps = conn.prepareStatement("INSERT INTO utilizadores (nome, username, password_hash, perfil, email, telefone, morada) VALUES (?, ?, ?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, request.getParameter("nome")); ps.setString(2, request.getParameter("username")); ps.setString(3, sha256(password)); ps.setString(4, request.getParameter("perfil")); ps.setString(5, request.getParameter("email")); ps.setString(6, request.getParameter("telefone")); ps.setString(7, request.getParameter("morada"));
            ps.executeUpdate();
            ResultSet rsNovo = ps.getGeneratedKeys();
            if (rsNovo.next()) {
                PreparedStatement psCart = conn.prepareStatement("INSERT INTO carteiras (utilizador_id, nome, saldo, tipo) VALUES (?, ?, 0.00, 'CLIENTE')");
                psCart.setInt(1, rsNovo.getInt(1)); psCart.setString(2, "Carteira " + request.getParameter("nome")); psCart.executeUpdate(); psCart.close();
            }
            rsNovo.close(); ps.close();
        }
        mensagem = "Utilizador guardado.";
    } else if ("inativar".equals(acao)) {
        PreparedStatement ps = conn.prepareStatement("UPDATE utilizadores SET ativo = NOT ativo WHERE id=?");
        ps.setInt(1, id); ps.executeUpdate(); ps.close();
        mensagem = "Estado do utilizador alterado.";
    }
}
PreparedStatement psLista = conn.prepareStatement("SELECT * FROM utilizadores ORDER BY perfil, nome");
ResultSet rs = psLista.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="UTF-8"><title>FelixUberShop - Gestão de Utilizadores</title><link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e"></head>
<body><%@ include file="header.html" %>
<main class="page-content">
    <section class="card">
        <h2>Gestão de Utilizadores</h2>
        <% if (!mensagem.isEmpty()) { %><p class="login-success"><%= h(mensagem) %></p><% } %>
        <form method="post" class="form-grid">
            <input type="hidden" name="acao" value="guardar">
            <label>Nome<input type="text" name="nome" required></label>
            <label>Username<input type="text" name="username" required></label>
            <label>Password<input type="password" name="password" required></label>
            <label>Perfil<select name="perfil"><option>CLIENTE</option><option>FUNCIONARIO</option><option>ADMIN</option></select></label>
            <label>Email<input type="email" name="email"></label>
            <label>Telefone<input type="text" name="telefone"></label>
            <label class="full-row">Morada<input type="text" name="morada"></label>
            <div class="form-actions"><button type="submit">Criar utilizador</button></div>
        </form>
    </section>
    <section class="card"><div class="table-wrap"><table><thead><tr><th>Nome</th><th>Username</th><th>Perfil</th><th>Ativo</th><th>Ações</th></tr></thead><tbody>
    <% while (rs.next()) { %>
        <tr>
            <form method="post">
                <input type="hidden" name="acao" value="guardar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                <td><input type="text" name="nome" value="<%= h(rs.getString("nome")) %>" required></td>
                <td><%= h(rs.getString("username")) %><input type="hidden" name="email" value="<%= h(rs.getString("email")) %>"><input type="hidden" name="telefone" value="<%= h(rs.getString("telefone")) %>"><input type="hidden" name="morada" value="<%= h(rs.getString("morada")) %>"></td>
                <td><select name="perfil"><option <%= "CLIENTE".equals(rs.getString("perfil")) ? "selected" : "" %>>CLIENTE</option><option <%= "FUNCIONARIO".equals(rs.getString("perfil")) ? "selected" : "" %>>FUNCIONARIO</option><option <%= "ADMIN".equals(rs.getString("perfil")) ? "selected" : "" %>>ADMIN</option></select></td>
                <td><%= rs.getBoolean("ativo") ? "Sim" : "Não" %></td>
                <td><input type="password" name="password" placeholder="Nova password"><button type="submit">Guardar</button>
            </form>
            <form method="post" class="inline-form"><input type="hidden" name="acao" value="inativar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>"><button type="submit">Ativar/Inativar</button></form></td>
        </tr>
    <% } %>
    </tbody></table></div></section>
</main>
<%@ include file="footer.html" %></body></html>
<% rs.close(); psLista.close(); conn.close(); %>
