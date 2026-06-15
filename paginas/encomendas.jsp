<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Histórico e gestão simples de encomendas. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int userId = (Integer) session.getAttribute("user_id");
String perfil = (String) session.getAttribute("perfil");
boolean gestor = "FUNCIONARIO".equals(perfil) || "ADMIN".equals(perfil);
int clienteId = gestor ? inteiro(request.getParameter("cliente_id"), 0) : userId;
String mensagem = "";
Connection conn = dbConnect();

if ("POST".equalsIgnoreCase(request.getMethod())) {
    conn.setAutoCommit(false);
    try {
        String acao = request.getParameter("acao");
        clienteId = gestor ? inteiro(request.getParameter("cliente_id"), 0) : userId;

        if ("cancelar".equals(acao)) {
            int encomendaId = inteiro(request.getParameter("encomenda_id"), 0);
            PreparedStatement psBusca = conn.prepareStatement(
                    "SELECT e.total, e.codigo, e.cliente_id, cc.id AS carteira_cliente " +
                    "FROM encomendas e JOIN carteiras cc ON cc.utilizador_id = e.cliente_id " +
                    "WHERE e.id = ? AND e.estado <> 'CANCELADA' " +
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
                int clienteEncomenda = rsBusca.getInt("cliente_id");
                String codigo = rsBusca.getString("codigo");

                PreparedStatement psLojaBusca = conn.prepareStatement("SELECT id FROM carteiras WHERE tipo = 'LOJA' AND ativa = TRUE LIMIT 1");
                ResultSet rsLojaBusca = psLojaBusca.executeQuery();
                if (rsLojaBusca.next()) {
                    int carteiraLoja = rsLojaBusca.getInt("id");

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
                    mensagem = "Carteira da loja não encontrada.";
                }
                rsLojaBusca.close();
                psLojaBusca.close();
            } else {
                mensagem = "Encomenda não encontrada ou já cancelada.";
            }
            rsBusca.close();
            psBusca.close();
        } else if ("editar".equals(acao)) {
            int encomendaId = inteiro(request.getParameter("encomenda_id"), 0);
            PreparedStatement psEdita = conn.prepareStatement(
                    "UPDATE encomendas SET observacoes = ? WHERE id = ? " + (gestor ? "" : "AND cliente_id = ?")
            );
            psEdita.setString(1, request.getParameter("observacoes"));
            psEdita.setInt(2, encomendaId);
            if (!gestor) {
                psEdita.setInt(3, userId);
            }
            psEdita.executeUpdate();
            psEdita.close();
            mensagem = "Encomenda atualizada.";
        }

        conn.commit();
    } catch (Exception e) {
        conn.rollback();
        mensagem = "Erro: " + e.getMessage();
    } finally {
        conn.setAutoCommit(true);
    }
}
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Encomendas</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <h2>Encomendas</h2>
            <% if (!mensagem.isEmpty()) { %>
                <p class="login-success"><%= h(mensagem) %></p>
            <% } %>

            <% if (gestor) { %>
                <form method="get" class="toolbar">
                    <select name="cliente_id">
                        <option value="0">Todos os clientes</option>
                        <%
                        PreparedStatement psClientes = conn.prepareStatement("SELECT id, nome, username FROM utilizadores WHERE perfil = 'CLIENTE' AND ativo = TRUE ORDER BY nome");
                        ResultSet rsClientes = psClientes.executeQuery();
                        while (rsClientes.next()) {
                            int idCliente = rsClientes.getInt("id");
                        %>
                            <option value="<%= idCliente %>" <%= idCliente == clienteId ? "selected" : "" %>><%= h(rsClientes.getString("nome")) %> (<%= h(rsClientes.getString("username")) %>)</option>
                        <% } rsClientes.close(); psClientes.close(); %>
                    </select>
                    <button type="submit">Filtrar</button>
                </form>
            <% } %>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr><th>Código</th><th>Cliente</th><th>Data</th><th>Produtos</th><th>Total</th><th>Estado</th><th>Ações</th></tr>
                    </thead>
                    <tbody>
                    <%
                    PreparedStatement psLista = conn.prepareStatement(
                            "SELECT e.id, e.codigo, u.nome AS cliente, e.data_encomenda, e.total, e.estado, e.observacoes, " +
                            "GROUP_CONCAT(CONCAT(l.quantidade, ' x ', p.nome) ORDER BY p.nome SEPARATOR ', ') AS produtos " +
                            "FROM encomendas e JOIN utilizadores u ON u.id = e.cliente_id " +
                            "LEFT JOIN encomenda_linhas l ON l.encomenda_id = e.id " +
                            "LEFT JOIN produtos p ON p.id = l.produto_id " +
                            (gestor ? "WHERE (? = 0 OR e.cliente_id = ?) " : "WHERE e.cliente_id = ? ") +
                            "GROUP BY e.id, e.codigo, u.nome, e.data_encomenda, e.total, e.estado, e.observacoes " +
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
                            <td><%= h(rsLista.getString("produtos")) %></td>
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
