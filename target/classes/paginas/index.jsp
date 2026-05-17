<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página inicial -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Index</title>
    <!-- Folha de estilos partilhada por todo o site -->
    <link rel="stylesheet" href="style.css?v=20260425f">
</head>
<body>
    <%-- Inclusão do cabeçalho comum a todas as páginas --%>
    <%@ include file="header.html" %>

    <!-- Conteúdo principal da página pública inicial -->
    <main class="page-content">
        <!-- Destaques de lojas -->
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Lojas em Destaque</h2>
                <a class="secao-link" href="lojas.jsp">Ver todas</a>
            </div>
            <div class="cards-row cards-row--home">
                <jsp:include page="partials/lojas_cards.jsp" />
            </div>
        </section>

        <!-- Destaques de promoções -->
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Promoções em Destaque</h2>
                <a class="secao-link" href="promocoes.jsp">Ver mais</a>
            </div>
            <div class="cards-row cards-row--home">
                <jsp:include page="partials/promocoes_cards.jsp" />
            </div>
        </section>
    </main>

    <%-- Inclusão do rodapé comum a todas as páginas --%>
    <%@ include file="footer.html" %>
</body>
</html>
