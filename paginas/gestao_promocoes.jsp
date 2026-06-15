<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Gestão de promoções reservada a administradores. */
if (session.getAttribute("user_id") == null || !"ADMIN".equals(session.getAttribute("perfil"))) {
    response.sendRedirect("login.jsp");
    return;
}
Connection conn = dbConnect();
String mensagem = "";
int adminId = (Integer) session.getAttribute("user_id");
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String acao = request.getParameter("acao");
    int id = inteiro(request.getParameter("id"), 0);
    if ("guardar".equals(acao)) {
        if (id > 0) {
            PreparedStatement ps = conn.prepareStatement("UPDATE promocoes SET titulo=?, descricao=?, destaque=?, data_fim=? WHERE id=?");
            ps.setString(1, request.getParameter("titulo")); ps.setString(2, request.getParameter("descricao")); ps.setString(3, request.getParameter("destaque")); ps.setString(4, request.getParameter("data_fim")); ps.setInt(5, id);
            ps.executeUpdate(); ps.close();
        } else {
            PreparedStatement ps = conn.prepareStatement("INSERT INTO promocoes (utilizador_id, titulo, descricao, destaque, data_fim) VALUES (?, ?, ?, ?, ?)");
            ps.setInt(1, adminId); ps.setString(2, request.getParameter("titulo")); ps.setString(3, request.getParameter("descricao")); ps.setString(4, request.getParameter("destaque")); ps.setString(5, request.getParameter("data_fim"));
            ps.executeUpdate(); ps.close();
        }
        mensagem = "Promoção guardada.";
    } else if ("inativar".equals(acao)) {
        PreparedStatement ps = conn.prepareStatement("UPDATE promocoes SET ativo = NOT ativo WHERE id=?");
        ps.setInt(1, id); ps.executeUpdate(); ps.close();
        mensagem = "Estado da promoção alterado.";
    }
}
PreparedStatement psLista = conn.prepareStatement(
        "SELECT p.*, u.username AS conta_username FROM promocoes p " +
        "JOIN utilizadores u ON u.id = p.utilizador_id " +
        "ORDER BY p.ativo DESC, p.data_fim DESC, p.titulo"
);
ResultSet rs = psLista.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="UTF-8"><title>FelixUberShop - Gestão de Promoções</title><link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e"></head>
<body><%@ include file="header.html" %>
<main class="page-content">
    <section class="card">
        <h2>Gestão de Promoções</h2>
        <% if (!mensagem.isEmpty()) { %><p class="login-success"><%= h(mensagem) %></p><% } %>
        <form method="post" class="form-grid">
            <input type="hidden" name="acao" value="guardar">
            <label>Título<input type="text" name="titulo" required></label>
            <label>Destaque<input type="text" name="destaque" placeholder="-20%" required></label>
            <label>Validade<input type="date" name="data_fim"></label>
            <label class="full-row">Descrição<input type="text" name="descricao" required></label>
            <div class="form-actions"><button type="submit">Criar promoção</button></div>
        </form>
    </section>
    <section class="card">
        <div class="table-wrap"><table><thead><tr><th>Título</th><th>Destaque</th><th>Validade</th><th>Conta</th><th>Ativa</th><th>Ações</th></tr></thead><tbody>
        <% while (rs.next()) { %>
            <tr>
                <form method="post">
                    <input type="hidden" name="acao" value="guardar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                    <td><input type="text" name="titulo" value="<%= h(rs.getString("titulo")) %>" required><input type="hidden" name="descricao" value="<%= h(rs.getString("descricao")) %>"></td>
                    <td><input type="text" name="destaque" value="<%= h(rs.getString("destaque")) %>" required></td>
                    <td><input type="date" name="data_fim" value="<%= h(rs.getString("data_fim")) %>"></td>
                    <td><%= h(rs.getString("conta_username")) %></td>
                    <td><%= rs.getBoolean("ativo") ? "Sim" : "Não" %></td>
                    <td><button type="submit">Guardar</button>
                </form>
                <form method="post" class="inline-form"><input type="hidden" name="acao" value="inativar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>"><button type="submit">Ativar/Inativar</button></form></td>
            </tr>
        <% } %>
        </tbody></table></div>
    </section>
</main>
<%@ include file="footer.html" %></body></html>
<% rs.close(); psLista.close(); conn.close(); %>
