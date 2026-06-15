<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%

/* Página inicial com dados públicos da mercearia e promoções apenas após login. */
String perfilPagina = (String) session.getAttribute("perfil");
boolean utilizadorAutenticado = session.getAttribute("user_id") != null;
boolean mostrarPublico = !utilizadorAutenticado || "CLIENTE".equals(perfilPagina);
boolean gestorPagina = "FUNCIONARIO".equals(perfilPagina) || "ADMIN".equals(perfilPagina);
boolean adminPagina = "ADMIN".equals(perfilPagina);

Connection conn = dbConnect();
PreparedStatement psPromos = conn.prepareStatement("SELECT titulo, descricao, destaque, data_fim FROM promocoes WHERE ativo = TRUE ORDER BY data_fim, titulo LIMIT 3");
ResultSet rsPromos = psPromos.executeQuery();
%>

<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Início</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <% if (mostrarPublico) { %>
        <section class="hero">
            <h1>FelixUberShop</h1>
            <p>Mercearia online com produtos frescos, encomendas pagas por carteira digital e atendimento em loja.</p>
            <div class="info-grid">
                <div><strong>Localização</strong><span>Av. da Liberdade 120, Lisboa</span></div>
                <div><strong>Contactos</strong><span>geral@felixubershop.pt · 210 000 000</span></div>
                <div><strong>Horário</strong><span>Segunda a domingo, 08:00 - 22:00</span></div>
            </div>
        </section>

        <% if (utilizadorAutenticado && rsPromos.isBeforeFirst()) { %>
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Informações e Promoções</h2>
                <a class="secao-link" href="<%= request.getContextPath() %>/paginas/promocoes.jsp">Ver todas</a>
            </div>
            <div class="cards-row">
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
            <p>Consulte produtos, preços e horários. Clientes autenticados podem consultar promoções e gerir saldo e encomendas.</p>
        </section>
        <% } else { %>
            <section class="card destaque-bloco">
                <div class="secao-topo">
                    <h2>Área de trabalho</h2>
                </div>
                <p>Aceda às páginas necessárias para gestão da loja.</p>

                <div class="cards-row">
                    <article class="item-card">
                        <h3>Encomendas</h3>
                        <p>Consultar histórico e atualizar encomendas.</p>
                        <a class="secao-link" href="<%= request.getContextPath() %>/paginas/encomendas.jsp">Abrir</a>
                    </article>

                    <% if (gestorPagina) { %>
                        <article class="item-card">
                            <h3>Carteiras</h3>
                            <p>Gerir saldos dos clientes.</p>
                            <a class="secao-link" href="<%= request.getContextPath() %>/paginas/gestao_carteiras.jsp">Abrir</a>
                        </article>

                        <article class="item-card">
                            <h3>Auditoria</h3>
                            <p>Consultar movimentos de carteira.</p>
                            <a class="secao-link" href="<%= request.getContextPath() %>/paginas/auditoria.jsp">Abrir</a>
                        </article>
                    <% } %>

                    <% if (adminPagina) { %>
                        <article class="item-card">
                            <h3>Gestão produtos</h3>
                            <p>Criar, editar e controlar produtos.</p>
                            <a class="secao-link" href="<%= request.getContextPath() %>/paginas/gestao_produtos.jsp">Abrir</a>
                        </article>

                        <article class="item-card">
                            <h3>Gestão promoções</h3>
                            <p>Criar e editar promoções.</p>
                            <a class="secao-link" href="<%= request.getContextPath() %>/paginas/gestao_promocoes.jsp">Abrir</a>
                        </article>

                        <article class="item-card">
                            <h3>Utilizadores</h3>
                            <p>Gerir contas e perfis de acesso.</p>
                            <a class="secao-link" href="<%= request.getContextPath() %>/paginas/gestao_utilizadores.jsp">Abrir</a>
                        </article>
                    <% } %>
                </div>
            </section>
        <% } %>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<% rsPromos.close(); psPromos.close(); conn.close(); %>
