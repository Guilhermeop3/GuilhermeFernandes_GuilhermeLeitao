<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Página pública para consulta, pesquisa e ordenação de produtos. */
boolean clienteProdutos = "CLIENTE".equals(session.getAttribute("perfil"));
int userId = clienteProdutos ? (Integer) session.getAttribute("user_id") : 0;
String mensagem = "";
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

/* Clientes podem criar encomendas a partir da lista de produtos. */
if (clienteProdutos && "POST".equalsIgnoreCase(request.getMethod())) {
    conn.setAutoCommit(false);
    try {
        ArrayList<Integer> produtosIds = new ArrayList<Integer>();
        ArrayList<Integer> quantidades = new ArrayList<Integer>();
        ArrayList<Double> precos = new ArrayList<Double>();
        double total = 0;

        PreparedStatement psPedido = conn.prepareStatement("SELECT id, nome, preco, stock FROM produtos WHERE ativo = TRUE ORDER BY id");
        ResultSet rsPedido = psPedido.executeQuery();
        while (rsPedido.next()) {
            int produtoId = rsPedido.getInt("id");
            boolean selecionado = request.getParameter("selecionado_" + produtoId) != null;
            int quantidade = inteiro(request.getParameter("qtd_" + produtoId), 1);
            if (selecionado) {
                if (quantidade < 1) {
                    throw new Exception("Quantidade inválida para " + rsPedido.getString("nome") + ".");
                }
                if (rsPedido.getInt("stock") < quantidade) {
                    throw new Exception("Stock insuficiente para " + rsPedido.getString("nome") + ".");
                }
                produtosIds.add(produtoId);
                quantidades.add(quantidade);
                precos.add(rsPedido.getDouble("preco"));
                total += quantidade * rsPedido.getDouble("preco");
            }
        }
        rsPedido.close();
        psPedido.close();

        if (produtosIds.isEmpty()) {
            mensagem = "Escolha pelo menos um produto.";
        } else {
            PreparedStatement psCarteira = conn.prepareStatement("SELECT id, saldo FROM carteiras WHERE utilizador_id = ? AND ativa = TRUE");
            psCarteira.setInt(1, userId);
            ResultSet rsCarteira = psCarteira.executeQuery();

            PreparedStatement psLoja = conn.prepareStatement("SELECT id FROM carteiras WHERE tipo = 'LOJA' AND ativa = TRUE LIMIT 1");
            ResultSet rsLoja = psLoja.executeQuery();

            if (!rsCarteira.next()) {
                mensagem = "Carteira não encontrada.";
            } else if (!rsLoja.next()) {
                mensagem = "Carteira da loja não encontrada.";
            } else if (rsCarteira.getDouble("saldo") < total) {
                mensagem = "Saldo insuficiente na carteira.";
            } else {
                int carteiraCliente = rsCarteira.getInt("id");
                int carteiraLoja = rsLoja.getInt("id");
                String codigo = "C" + userId + "-" + new SimpleDateFormat("yyyyMMddHHmmss").format(new java.util.Date()) + "-" + Math.round(total * 100);

                PreparedStatement psEnc = conn.prepareStatement(
                        "INSERT INTO encomendas (codigo, cliente_id, criado_por_id, total, observacoes) VALUES (?, ?, ?, ?, '')",
                        Statement.RETURN_GENERATED_KEYS
                );
                psEnc.setString(1, codigo);
                psEnc.setInt(2, userId);
                psEnc.setInt(3, userId);
                psEnc.setDouble(4, total);
                psEnc.executeUpdate();
                ResultSet rsNovo = psEnc.getGeneratedKeys();
                rsNovo.next();
                int encomendaId = rsNovo.getInt(1);
                rsNovo.close();
                psEnc.close();

                for (int i = 0; i < produtosIds.size(); i++) {
                    PreparedStatement psLinha = conn.prepareStatement(
                            "INSERT INTO encomenda_linhas (encomenda_id, produto_id, quantidade, preco_unitario) VALUES (?, ?, ?, ?)"
                    );
                    psLinha.setInt(1, encomendaId);
                    psLinha.setInt(2, produtosIds.get(i));
                    psLinha.setInt(3, quantidades.get(i));
                    psLinha.setDouble(4, precos.get(i));
                    psLinha.executeUpdate();
                    psLinha.close();

                    PreparedStatement psStock = conn.prepareStatement("UPDATE produtos SET stock = stock - ? WHERE id = ?");
                    psStock.setInt(1, quantidades.get(i));
                    psStock.setInt(2, produtosIds.get(i));
                    psStock.executeUpdate();
                    psStock.close();
                }

                PreparedStatement psPagamento = conn.prepareStatement("UPDATE carteiras SET saldo = saldo - ? WHERE id = ?");
                psPagamento.setDouble(1, total);
                psPagamento.setInt(2, carteiraCliente);
                psPagamento.executeUpdate();
                psPagamento.close();

                PreparedStatement psRecebe = conn.prepareStatement("UPDATE carteiras SET saldo = saldo + ? WHERE id = ?");
                psRecebe.setDouble(1, total);
                psRecebe.setInt(2, carteiraLoja);
                psRecebe.executeUpdate();
                psRecebe.close();

                PreparedStatement psAud = conn.prepareStatement(
                        "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES ('PAGAMENTO', ?, ?, ?, ?, ?)"
                );
                psAud.setDouble(1, total);
                psAud.setInt(2, carteiraCliente);
                psAud.setInt(3, carteiraLoja);
                psAud.setInt(4, userId);
                psAud.setString(5, "Pagamento da encomenda " + codigo);
                psAud.executeUpdate();
                psAud.close();

                mensagem = "Encomenda criada com o código " + codigo + ".";
            }
            rsLoja.close();
            psLoja.close();
            rsCarteira.close();
            psCarteira.close();
        }
        conn.commit();
    } catch (Exception e) {
        conn.rollback();
        mensagem = "Erro: " + e.getMessage();
    } finally {
        conn.setAutoCommit(true);
    }
}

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
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <div class="secao-topo">
                <h2>Produtos</h2>
            </div>
            <% if (!mensagem.isEmpty()) { %>
                <p class="login-success"><%= h(mensagem) %></p>
            <% } %>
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

            <% if (clienteProdutos) { %>
            <form method="post">
            <% } %>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <% if (clienteProdutos) { %><th class="col-check"></th><% } %>
                            <th>Produto</th>
                            <th>Categoria</th>
                            <th>Descrição</th>
                            <% if (clienteProdutos) { %><th>Quantidade</th><% } %>
                            <th>Preço</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% while (rs.next()) { %>
                        <tr>
                            <% if (clienteProdutos) { %>
                                <td class="col-check">
                                    <input type="checkbox" name="selecionado_<%= rs.getInt("id") %>" value="1">
                                </td>
                            <% } %>
                            <td><%= h(rs.getString("nome")) %></td>
                            <td><%= h(rs.getString("categoria")) %></td>
                            <td><%= h(rs.getString("descricao")) %></td>
                            <% if (clienteProdutos) { %>
                                <td>
                                    <select name="qtd_<%= rs.getInt("id") %>">
                                        <% for (int i = 1; i <= 10; i++) { %>
                                            <option value="<%= i %>"><%= i %></option>
                                        <% } %>
                                    </select>
                                </td>
                            <% } %>
                            <td><%= String.format("%.2f €", rs.getDouble("preco")) %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
            <% if (clienteProdutos) { %>
                <div class="form-actions produtos-actions">
                    <button type="submit">Criar encomenda</button>
                </div>
            </form>
            <% } %>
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
