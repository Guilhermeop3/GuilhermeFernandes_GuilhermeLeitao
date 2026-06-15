<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Gestão de produtos reservada a administradores. */
if (session.getAttribute("user_id") == null || !"ADMIN".equals(session.getAttribute("perfil"))) {
    response.sendRedirect("login.jsp");
    return;
}
String mensagem = "";
Connection conn = dbConnect();
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String acao = request.getParameter("acao");
    int id = inteiro(request.getParameter("id"), 0);
    if ("guardar".equals(acao)) {
        String nome = request.getParameter("nome");
        String categoria = request.getParameter("categoria");
        String descricao = request.getParameter("descricao");
        double preco = decimal(request.getParameter("preco"), 0);
        int stock = inteiro(request.getParameter("stock"), 0);
        if (id > 0) {
            PreparedStatement ps = conn.prepareStatement("UPDATE produtos SET nome=?, categoria=?, descricao=?, preco=?, stock=? WHERE id=?");
            ps.setString(1, nome); ps.setString(2, categoria); ps.setString(3, descricao); ps.setDouble(4, preco); ps.setInt(5, stock); ps.setInt(6, id);
            ps.executeUpdate(); ps.close();
        } else {
            PreparedStatement ps = conn.prepareStatement("INSERT INTO produtos (nome, categoria, descricao, preco, stock) VALUES (?, ?, ?, ?, ?)");
            ps.setString(1, nome); ps.setString(2, categoria); ps.setString(3, descricao); ps.setDouble(4, preco); ps.setInt(5, stock);
            ps.executeUpdate(); ps.close();
        }
        mensagem = "Produto guardado.";
    } else if ("inativar".equals(acao)) {
        PreparedStatement ps = conn.prepareStatement("UPDATE produtos SET ativo = NOT ativo WHERE id=?");
        ps.setInt(1, id); ps.executeUpdate(); ps.close();
        mensagem = "Estado do produto alterado.";
    }
}
String ordenar = request.getParameter("ordenar");
String orderSql = "nome ASC";
if ("preco".equals(ordenar)) orderSql = "preco ASC";
if ("categoria".equals(ordenar)) orderSql = "categoria ASC, nome ASC";
PreparedStatement psLista = conn.prepareStatement("SELECT * FROM produtos ORDER BY " + orderSql);
ResultSet rs = psLista.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="UTF-8"><title>FelixUberShop - Gestão de Produtos</title><link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e"></head>
<body>
<%@ include file="header.html" %>
<main class="page-content">
    <section class="card">
        <h2>Gestão de Produtos</h2>
        <% if (!mensagem.isEmpty()) { %><p class="login-success"><%= h(mensagem) %></p><% } %>
        <form method="post" class="form-grid">
            <input type="hidden" name="acao" value="guardar">
            <label>Nome<input type="text" name="nome" required></label>
            <label>Categoria<input type="text" name="categoria" required></label>
            <label>Preço<input type="number" step="0.01" min="0" name="preco" required></label>
            <label>Stock<input type="number" min="0" name="stock" required></label>
            <label class="full-row">Descrição<input type="text" name="descricao" required></label>
            <div class="form-actions"><button type="submit">Criar produto</button></div>
        </form>
    </section>
    <section class="card">
        <form method="get" class="toolbar">
            <select name="ordenar"><option value="nome">Nome</option><option value="categoria">Categoria</option><option value="preco">Preço</option></select>
            <button type="submit">Ordenar</button>
        </form>
        <div class="table-wrap"><table><thead><tr><th>Produto</th><th>Categoria</th><th>Preço</th><th>Stock</th><th>Ativo</th><th>Ações</th></tr></thead><tbody>
        <% while (rs.next()) { %>
            <tr>
                <form method="post">
                    <input type="hidden" name="acao" value="guardar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                    <td><input type="text" name="nome" value="<%= h(rs.getString("nome")) %>" required></td>
                    <td><input type="text" name="categoria" value="<%= h(rs.getString("categoria")) %>" required></td>
                    <td><input type="number" step="0.01" name="preco" value="<%= rs.getDouble("preco") %>" required></td>
                    <td><input type="number" name="stock" value="<%= rs.getInt("stock") %>" required></td>
                    <td><%= rs.getBoolean("ativo") ? "Sim" : "Não" %></td>
                    <td><input type="hidden" name="descricao" value="<%= h(rs.getString("descricao")) %>"><button type="submit">Guardar</button>
                </form>
                <form method="post" class="inline-form"><input type="hidden" name="acao" value="inativar"><input type="hidden" name="id" value="<%= rs.getInt("id") %>"><button type="submit">Ativar/Inativar</button></form></td>
            </tr>
        <% } %>
        </tbody></table></div>
    </section>
</main>
<%@ include file="footer.html" %>
</body></html>
<% rs.close(); psLista.close(); conn.close(); %>
