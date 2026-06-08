<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Gestão de encomendas para cliente, funcionário e administrador. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int userId = (Integer) session.getAttribute("user_id");
String perfil = (String) session.getAttribute("perfil");
boolean gestor = "FUNCIONARIO".equals(perfil) || "ADMIN".equals(perfil);
String mensagem = "";
Connection conn = dbConnect();

/* Determina o cliente em trabalho. Clientes só podem gerir as suas encomendas. */
int clienteId = gestor ? inteiro(request.getParameter("cliente_id"), userId) : userId;

conn.setAutoCommit(false);
try {
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String acao = request.getParameter("acao");
        clienteId = gestor ? inteiro(request.getParameter("cliente_id"), userId) : userId;

        if ("criar".equals(acao)) {
            int produtoId = inteiro(request.getParameter("produto_id"), 0);
            int quantidade = inteiro(request.getParameter("quantidade"), 1);

            PreparedStatement psProduto = conn.prepareStatement("SELECT nome, preco, stock FROM produtos WHERE id = ? AND ativo = TRUE");
            psProduto.setInt(1, produtoId);
            ResultSet rsProduto = psProduto.executeQuery();
            if (!rsProduto.next() || quantidade <= 0 || rsProduto.getInt("stock") < quantidade) {
                mensagem = "Produto inválido ou stock insuficiente.";
            } else {
                double preco = rsProduto.getDouble("preco");
                double total = preco * quantidade;

                PreparedStatement psCarteiras = conn.prepareStatement(
                        "SELECT c.id, c.saldo, loja.id AS loja_id FROM carteiras c CROSS JOIN carteiras loja " +
                        "WHERE c.utilizador_id = ? AND c.ativa = TRUE AND loja.tipo = 'LOJA' LIMIT 1"
                );
                psCarteiras.setInt(1, clienteId);
                ResultSet rsCarteiras = psCarteiras.executeQuery();
                if (!rsCarteiras.next() || rsCarteiras.getDouble("saldo") < total) {
                    mensagem = "Saldo insuficiente na carteira do cliente.";
                } else {
                    int carteiraCliente = rsCarteiras.getInt("id");
                    int carteiraLoja = rsCarteiras.getInt("loja_id");
                    String codigo = "C" + clienteId + "-" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()) + "-" + Math.round(total * 100);

                    PreparedStatement psEnc = conn.prepareStatement(
                            "INSERT INTO encomendas (codigo, cliente_id, criado_por_id, total, observacoes) VALUES (?, ?, ?, ?, ?)",
                            Statement.RETURN_GENERATED_KEYS
                    );
                    psEnc.setString(1, codigo);
                    psEnc.setInt(2, clienteId);
                    psEnc.setInt(3, userId);
                    psEnc.setDouble(4, total);
                    psEnc.setString(5, request.getParameter("observacoes"));
                    psEnc.executeUpdate();
                    ResultSet rsNovo = psEnc.getGeneratedKeys();
                    rsNovo.next();
                    int encomendaId = rsNovo.getInt(1);
                    rsNovo.close();
                    psEnc.close();

                    PreparedStatement psLinha = conn.prepareStatement(
                            "INSERT INTO encomenda_linhas (encomenda_id, produto_id, quantidade, preco_unitario) VALUES (?, ?, ?, ?)"
                    );
                    psLinha.setInt(1, encomendaId);
                    psLinha.setInt(2, produtoId);
                    psLinha.setInt(3, quantidade);
                    psLinha.setDouble(4, preco);
                    psLinha.executeUpdate();
                    psLinha.close();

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

                    PreparedStatement psStock = conn.prepareStatement("UPDATE produtos SET stock = stock - ? WHERE id = ?");
                    psStock.setInt(1, quantidade);
                    psStock.setInt(2, produtoId);
                    psStock.executeUpdate();
                    psStock.close();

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
                rsCarteiras.close();
                psCarteiras.close();
            }
            rsProduto.close();
            psProduto.close();
        } else if ("cancelar".equals(acao)) {
            int encomendaId = inteiro(request.getParameter("encomenda_id"), 0);
            PreparedStatement psBusca = conn.prepareStatement(
                    "SELECT e.total, e.codigo, e.cliente_id, cc.id AS carteira_cliente, loja.id AS carteira_loja " +
                    "FROM encomendas e JOIN carteiras cc ON cc.utilizador_id = e.cliente_id CROSS JOIN carteiras loja " +
                    "WHERE e.id = ? AND e.estado <> 'CANCELADA' AND loja.tipo = 'LOJA' " +
                    (gestor ? "" : "AND e.cliente_id = ? ") + "LIMIT 1"
            );
            psBusca.setInt(1, encomendaId);
            if (!gestor) {
                psBusca.setInt(2, userId);
            }
            ResultSet rsBusca = psBusca.executeQuery();
            if (rsBusca.next()) {
                double total = rsBusca.getDouble("total");
                int carteiraCliente = rsBusca.getInt("carteira_cliente");
                int carteiraLoja = rsBusca.getInt("carteira_loja");
                int clienteEncomenda = rsBusca.getInt("cliente_id");
                String codigo = rsBusca.getString("codigo");

                PreparedStatement psCancela = conn.prepareStatement("UPDATE encomendas SET estado = 'CANCELADA' WHERE id = ?");
                psCancela.setInt(1, encomendaId);
                psCancela.executeUpdate();
                psCancela.close();

                PreparedStatement psRep = conn.prepareStatement("UPDATE carteiras SET saldo = saldo + ? WHERE id = ?");
                psRep.setDouble(1, total);
                psRep.setInt(2, carteiraCliente);
                psRep.executeUpdate();
                psRep.close();

                PreparedStatement psLoja = conn.prepareStatement("UPDATE carteiras SET saldo = saldo - ? WHERE id = ?");
                psLoja.setDouble(1, total);
                psLoja.setInt(2, carteiraLoja);
                psLoja.executeUpdate();
                psLoja.close();

                /* Ao cancelar, devolve ao stock as quantidades de todas as linhas da encomenda. */
                PreparedStatement psStock = conn.prepareStatement(
                        "UPDATE produtos p JOIN encomenda_linhas l ON l.produto_id = p.id " +
                        "SET p.stock = p.stock + l.quantidade WHERE l.encomenda_id = ?"
                );
                psStock.setInt(1, encomendaId);
                psStock.executeUpdate();
                psStock.close();

                PreparedStatement psAud = conn.prepareStatement(
                        "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES ('REEMBOLSO', ?, ?, ?, ?, ?)"
                );
                psAud.setDouble(1, total);
                psAud.setInt(2, carteiraLoja);
                psAud.setInt(3, carteiraCliente);
                psAud.setInt(4, userId);
                psAud.setString(5, "Cancelamento da encomenda " + codigo);
                psAud.executeUpdate();
                psAud.close();
                clienteId = clienteEncomenda;
                mensagem = "Encomenda cancelada e saldo reembolsado.";
            } else {
                mensagem = "Encomenda não encontrada ou já cancelada.";
            }
            rsBusca.close();
            psBusca.close();
        } else if ("editar".equals(acao)) {
            int encomendaId = inteiro(request.getParameter("encomenda_id"), 0);
            String observacoes = request.getParameter("observacoes");
            PreparedStatement psEdita = conn.prepareStatement(
                    "UPDATE encomendas SET observacoes = ? WHERE id = ? " + (gestor ? "" : "AND cliente_id = ?")
            );
            psEdita.setString(1, observacoes);
            psEdita.setInt(2, encomendaId);
            if (!gestor) {
                psEdita.setInt(3, userId);
            }
            psEdita.executeUpdate();
            psEdita.close();
            mensagem = "Encomenda atualizada.";
        }
    }
    conn.commit();
} catch (Exception e) {
    conn.rollback();
    mensagem = "Erro: " + e.getMessage();
} finally {
    conn.setAutoCommit(true);
}
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Encomendas</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260517">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <h2>Nova Encomenda</h2>
            <% if (!mensagem.isEmpty()) { %>
                <p class="login-success"><%= h(mensagem) %></p>
            <% } %>
            <form method="post" class="form-grid">
                <input type="hidden" name="acao" value="criar">
                <% if (gestor) { %>
                    <label>Cliente
                        <select name="cliente_id">
                        <%
                        PreparedStatement psClientes = conn.prepareStatement("SELECT id, nome, username FROM utilizadores WHERE perfil = 'CLIENTE' AND ativo = TRUE ORDER BY nome");
                        ResultSet rsClientes = psClientes.executeQuery();
                        while (rsClientes.next()) {
                            int idCliente = rsClientes.getInt("id");
                        %>
                            <option value="<%= idCliente %>" <%= idCliente == clienteId ? "selected" : "" %>><%= h(rsClientes.getString("nome")) %> (<%= h(rsClientes.getString("username")) %>)</option>
                        <% } rsClientes.close(); psClientes.close(); %>
                        </select>
                    </label>
                <% } %>
                <label>Produto
                    <select name="produto_id">
                    <%
                    PreparedStatement psProdutos = conn.prepareStatement("SELECT id, nome, preco, stock FROM produtos WHERE ativo = TRUE AND stock > 0 ORDER BY nome");
                    ResultSet rsProdutos = psProdutos.executeQuery();
                    while (rsProdutos.next()) {
                    %>
                        <option value="<%= rsProdutos.getInt("id") %>"><%= h(rsProdutos.getString("nome")) %> - <%= String.format("%.2f €", rsProdutos.getDouble("preco")) %> (<%= rsProdutos.getInt("stock") %>)</option>
                    <% } rsProdutos.close(); psProdutos.close(); %>
                    </select>
                </label>
                <label>Quantidade
                    <input type="number" min="1" name="quantidade" value="1" required>
                </label>
                <label class="full-row">Observações
                    <input type="text" name="observacoes">
                </label>
                <div class="form-actions">
                    <button type="submit">Criar encomenda</button>
                </div>
            </form>
        </section>

        <section class="card">
            <h2>Encomendas</h2>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr><th>Código</th><th>Cliente</th><th>Data</th><th>Produto</th><th>Total</th><th>Estado</th><th>Ações</th></tr>
                    </thead>
                    <tbody>
                    <%
                    PreparedStatement psLista = conn.prepareStatement(
                            "SELECT e.id, e.codigo, u.nome AS cliente, e.data_encomenda, e.total, e.estado, e.observacoes, " +
                            "p.nome AS produto, l.quantidade FROM encomendas e JOIN utilizadores u ON u.id = e.cliente_id " +
                            "JOIN encomenda_linhas l ON l.encomenda_id = e.id JOIN produtos p ON p.id = l.produto_id " +
                            (gestor ? "WHERE (? = 0 OR e.cliente_id = ?) " : "WHERE e.cliente_id = ? ") +
                            "ORDER BY e.data_encomenda DESC"
                    );
                    if (gestor) {
                        psLista.setInt(1, clienteId);
                        psLista.setInt(2, clienteId);
                    } else {
                        psLista.setInt(1, userId);
                    }
                    ResultSet rsLista = psLista.executeQuery();
                    while (rsLista.next()) {
                    %>
                        <tr>
                            <td><%= h(rsLista.getString("codigo")) %></td>
                            <td><%= h(rsLista.getString("cliente")) %></td>
                            <td><%= h(rsLista.getString("data_encomenda")) %></td>
                            <td><%= rsLista.getInt("quantidade") %> x <%= h(rsLista.getString("produto")) %></td>
                            <td><%= String.format("%.2f €", rsLista.getDouble("total")) %></td>
                            <td><%= h(rsLista.getString("estado")) %></td>
                            <td>
                                <form method="post" class="inline-form">
                                    <input type="hidden" name="acao" value="editar">
                                    <input type="hidden" name="encomenda_id" value="<%= rsLista.getInt("id") %>">
                                    <input type="hidden" name="cliente_id" value="<%= clienteId %>">
                                    <input type="text" name="observacoes" value="<%= h(rsLista.getString("observacoes")) %>" placeholder="Observações">
                                    <button type="submit">Guardar</button>
                                </form>
                                <% if (!"CANCELADA".equals(rsLista.getString("estado"))) { %>
                                    <form method="post" class="inline-form">
                                        <input type="hidden" name="acao" value="cancelar">
                                        <input type="hidden" name="encomenda_id" value="<%= rsLista.getInt("id") %>">
                                        <input type="hidden" name="cliente_id" value="<%= clienteId %>">
                                        <button type="submit">Cancelar</button>
                                    </form>
                                <% } %>
                            </td>
                        </tr>
                    <% } rsLista.close(); psLista.close(); %>
                    </tbody>
                </table>
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<%
conn.close();
%>
