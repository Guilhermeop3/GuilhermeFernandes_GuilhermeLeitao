<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%

/* Página inicial pública com dados da mercearia e promoções. */

Connection conn = dbConnect();
PreparedStatement psPromos = conn.prepareStatement("SELECT titulo, descricao, destaque, data_fim FROM promocoes WHERE ativo = TRUE ORDER BY data_fim, titulo LIMIT 3");
ResultSet rsPromos = psPromos.executeQuery();
%>

<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Início</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260517">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="hero">
            <h1>FelixUberShop</h1>
            <p>Mercearia online com produtos frescos, encomendas pagas por carteira digital e atendimento em loja.</p>
            <div class="info-grid">
                <div><strong>Localização</strong><span>Av. da Liberdade 120, Lisboa</span></div>
                <div><strong>Contactos</strong><span>geral@felixubershop.pt · 210 000 000</span></div>
                <div><strong>Horário</strong><span>Segunda a domingo, 08:00 - 22:00</span></div>
            </div>
        </section>

        <% if (rsPromos.isBeforeFirst()) { %>
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Informações e Promoções</h2>
                <a class="secao-link" href="<%= request.getContextPath() %>/paginas/promocoes.jsp">Ver todas</a>
            </div>
            <div class="cards-row cards-row--home">
                <% while (rsPromos.next()) { %>
                    <article class="item-card promocao-card">
                        <div class="promocao-card-info">
                            <p class="item-pill"><%= h(rsPromos.getString("destaque")) %></p>
                            <h3><%= h(rsPromos.getString("titulo")) %></h3>
                            <p><%= h(rsPromos.getString("descricao")) %></p>
                            <p class="item-meta">Válido até <%= h(rsPromos.getString("data_fim")) %></p>
                        </div>
                    </article>
                <% } %>
            </div>
        </section>
        <% } %>

        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Consulta rápida</h2>
                <a class="secao-link" href="<%= request.getContextPath() %>/paginas/produtos.jsp">Ver produtos</a>
            </div>
            <p>Consulte produtos, preços, horários e promoções. Clientes autenticados podem gerir saldo e encomendas.</p>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<% rsPromos.close(); psPromos.close(); conn.close(); %>
