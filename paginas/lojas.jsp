<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Lojas e Horários</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body class="page-lojas">
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card destaque-bloco">
            <div class="secao-topo"><h2>Lojas e Horários</h2></div>
            <div class="cards-row">
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Centro</h3><p>Av. da Liberdade 120, Lisboa</p><p class="item-meta">Horário: 08:00 - 22:00</p></div></article>
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Oriente</h3><p>Parque das Nações, Lisboa</p><p class="item-meta">Horário: 08:30 - 22:30</p></div></article>
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Benfica</h3><p>Rua António Sérgio 45, Lisboa</p><p class="item-meta">Horário: 09:00 - 21:30</p></div></article>
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Almada</h3><p>Av. 25 de Abril 18, Almada</p><p class="item-meta">Horário: 08:00 - 21:00</p></div></article>
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Cascais</h3><p>Rua Frederico Arouca 70, Cascais</p><p class="item-meta">Horário: 09:00 - 22:00</p></div></article>
                <article class="item-card loja-card"><div class="loja-card-info"><h3>Loja Oeiras</h3><p>Rua Quinta da Fonte 9, Oeiras</p><p class="item-meta">Horário: 08:30 - 21:30</p></div></article>
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
