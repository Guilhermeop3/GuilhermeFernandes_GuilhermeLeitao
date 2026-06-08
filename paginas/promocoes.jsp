<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Página pública com promoções dinâmicas ativas. */
Connection conn = dbConnect();
PreparedStatement ps = conn.prepareStatement("SELECT titulo, descricao, destaque, data_fim FROM promocoes WHERE ativo = TRUE ORDER BY data_fim, titulo");
ResultSet rs = ps.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Promoções</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260517">
</head>
<body class="page-promocoes">
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card destaque-bloco">
            <div class="secao-topo"><h2>Todas as Promoções</h2></div>
            <div class="cards-row">
            <% while (rs.next()) { %>
                <article class="item-card promocao-card">
                    <div class="promocao-card-info">
                        <p class="item-pill"><%= h(rs.getString("destaque")) %></p>
                        <h3><%= h(rs.getString("titulo")) %></h3>
                        <p><%= h(rs.getString("descricao")) %></p>
                        <p class="item-meta">Válido até <%= h(rs.getString("data_fim")) %></p>
                    </div>
                </article>
            <% } %>
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<% rs.close(); ps.close(); conn.close(); %>
