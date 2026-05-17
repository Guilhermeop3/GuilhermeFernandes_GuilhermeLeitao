<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <!-- Metadados básicos da página de lojas -->
    <meta charset="UTF-8">
    <title>FelixUberShop - Lojas</title>
    <link rel="stylesheet" href="style.css?v=20260425f">
</head>
<body class="page-lojas">
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card destaque-bloco">
            <div class="secao-topo">
                <h2>Todas as Lojas</h2>
            </div>
            <div class="cards-row">
                <jsp:include page="partials/lojas_cards.jsp" />
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
