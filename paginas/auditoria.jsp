<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Consulta de auditoria reservada a funcionários e administradores. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
String perfil = (String) session.getAttribute("perfil");
if (!"FUNCIONARIO".equals(perfil) && !"ADMIN".equals(perfil)) {
    response.sendRedirect("index.jsp");
    return;
}
String q = request.getParameter("q");
String ordenar = request.getParameter("ordenar");
String orderSql = "a.data_operacao DESC";
if ("valor".equals(ordenar)) orderSql = "a.valor DESC";
if ("operacao".equals(ordenar)) orderSql = "a.operacao ASC";
Connection conn = dbConnect();
PreparedStatement ps = conn.prepareStatement(
        "SELECT a.*, u.username, co.nome AS origem, cd.nome AS destino FROM auditoria_carteira a " +
        "JOIN utilizadores u ON u.id = a.utilizador_id " +
        "LEFT JOIN carteiras co ON co.id = a.carteira_origem_id " +
        "LEFT JOIN carteiras cd ON cd.id = a.carteira_destino_id " +
        "WHERE (? IS NULL OR a.operacao LIKE ? OR a.descricao LIKE ? OR u.username LIKE ?) ORDER BY " + orderSql
);
String termo = (q == null || q.trim().isEmpty()) ? null : "%" + q.trim() + "%";
ps.setString(1, termo); ps.setString(2, termo); ps.setString(3, termo); ps.setString(4, termo);
ResultSet rs = ps.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="UTF-8"><title>FelixUberShop - Auditoria</title><link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e"></head>
<body><%@ include file="header.html" %>
<main class="page-content">
    <section class="card">
        <h2>Auditoria de Carteiras</h2>
        <form method="get" class="toolbar">
            <input type="search" name="q" value="<%= h(q) %>" placeholder="Pesquisar">
            <select name="ordenar"><option value="data">Data</option><option value="operacao">Operação</option><option value="valor">Valor</option></select>
            <button type="submit">Filtrar</button>
        </form>
        <div class="table-wrap"><table><thead><tr><th>Data</th><th>Operação</th><th>Valor</th><th>Origem</th><th>Destino</th><th>Utilizador</th><th>Descrição</th></tr></thead><tbody>
        <% while (rs.next()) { %>
            <tr>
                <td><%= h(rs.getString("data_operacao")) %></td>
                <td><%= h(rs.getString("operacao")) %></td>
                <td><%= String.format("%.2f €", rs.getDouble("valor")) %></td>
                <td><%= h(rs.getString("origem")) %></td>
                <td><%= h(rs.getString("destino")) %></td>
                <td><%= h(rs.getString("username")) %></td>
                <td><%= h(rs.getString("descricao")) %></td>
            </tr>
        <% } %>
        </tbody></table></div>
    </section>
</main>
<%@ include file="footer.html" %></body></html>
<% rs.close(); ps.close(); conn.close(); %>
