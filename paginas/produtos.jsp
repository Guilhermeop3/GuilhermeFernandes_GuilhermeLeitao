<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Página pública para consulta, pesquisa e ordenação de produtos. */
String ordenar = request.getParameter("ordenar");
String pesquisa = request.getParameter("q");
if (ordenar == null) {
    ordenar = "nome";
}
String orderSql = "nome ASC";
if ("preco_asc".equals(ordenar)) {
    orderSql = "preco ASC";
} else if ("preco_desc".equals(ordenar)) {
    orderSql = "preco DESC";
} else if ("categoria".equals(ordenar)) {
    orderSql = "categoria ASC, nome ASC";
}

Connection conn = dbConnect();
PreparedStatement ps = conn.prepareStatement(
        "SELECT id, nome, categoria, descricao, preco, stock FROM produtos " +
        "WHERE ativo = TRUE AND (? IS NULL OR nome LIKE ? OR categoria LIKE ?) ORDER BY " + orderSql
);
String termo = (pesquisa == null || pesquisa.trim().isEmpty()) ? null : "%" + pesquisa.trim() + "%";
ps.setString(1, termo);
ps.setString(2, termo);
ps.setString(3, termo);
ResultSet rs = ps.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Produtos</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260517">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <div class="secao-topo">
                <h2>Produtos</h2>
            </div>
            <form method="get" class="toolbar">
                <input type="search" name="q" placeholder="Pesquisar produto ou categoria" value="<%= h(pesquisa) %>">
                <select name="ordenar">
                    <option value="nome" <%= "nome".equals(ordenar) ? "selected" : "" %>>Nome</option>
                    <option value="categoria" <%= "categoria".equals(ordenar) ? "selected" : "" %>>Categoria</option>
                    <option value="preco_asc" <%= "preco_asc".equals(ordenar) ? "selected" : "" %>>Preço crescente</option>
                    <option value="preco_desc" <%= "preco_desc".equals(ordenar) ? "selected" : "" %>>Preço decrescente</option>
                </select>
                <button type="submit">Filtrar</button>
            </form>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Produto</th>
                            <th>Categoria</th>
                            <th>Descrição</th>
                            <th>Preço</th>
                            <th>Stock</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% while (rs.next()) { %>
                        <tr>
                            <td><%= h(rs.getString("nome")) %></td>
                            <td><%= h(rs.getString("categoria")) %></td>
                            <td><%= h(rs.getString("descricao")) %></td>
                            <td><%= String.format("%.2f €", rs.getDouble("preco")) %></td>
                            <td><%= rs.getInt("stock") %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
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
