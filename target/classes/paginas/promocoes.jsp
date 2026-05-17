<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página de promoções -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Promoções</title>
    <link rel="stylesheet" href="style.css?v=20260425f">
</head>
<body class="page-promocoes">
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Todas as Promoções</h2>
            </div>
            <div class="cards-row">
                <jsp:include page="partials/promocoes_cards.jsp" />
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
