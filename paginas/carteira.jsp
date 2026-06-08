<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Área de carteira do utilizador autenticado. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int userId = (Integer) session.getAttribute("user_id");
String perfil = (String) session.getAttribute("perfil");
String mensagem = "";
Connection conn = dbConnect();
conn.setAutoCommit(false);

try {
    PreparedStatement psCarteira = conn.prepareStatement("SELECT id, saldo FROM carteiras WHERE utilizador_id = ? AND ativa = TRUE");
    psCarteira.setInt(1, userId);
    ResultSet rsCarteira = psCarteira.executeQuery();
    if (!rsCarteira.next()) {
        throw new Exception("Carteira não encontrada.");
    }
    int carteiraId = rsCarteira.getInt("id");
    rsCarteira.close();
    psCarteira.close();

    /* Adiciona ou retira saldo conforme o formulário submetido. */
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String operacao = request.getParameter("operacao");
        double valor = decimal(request.getParameter("valor"), 0);
        if (valor <= 0) {
            mensagem = "Indique um valor superior a zero.";
        } else if ("ADICIONAR".equals(operacao)) {
            PreparedStatement ps = conn.prepareStatement("UPDATE carteiras SET saldo = saldo + ? WHERE id = ?");
            ps.setDouble(1, valor);
            ps.setInt(2, carteiraId);
            ps.executeUpdate();
            ps.close();

            PreparedStatement psAud = conn.prepareStatement(
                    "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES ('ADICIONAR', ?, NULL, ?, ?, ?)"
            );
            psAud.setDouble(1, valor);
            psAud.setInt(2, carteiraId);
            psAud.setInt(3, userId);
            psAud.setString(4, "Adição de saldo pelo utilizador.");
            psAud.executeUpdate();
            psAud.close();
            mensagem = "Saldo adicionado.";
        } else if ("RETIRAR".equals(operacao)) {
            PreparedStatement psSaldo = conn.prepareStatement("SELECT saldo FROM carteiras WHERE id = ?");
            psSaldo.setInt(1, carteiraId);
            ResultSet rsSaldo = psSaldo.executeQuery();
            rsSaldo.next();
            double saldoAtual = rsSaldo.getDouble("saldo");
            rsSaldo.close();
            psSaldo.close();

            if (saldoAtual < valor) {
                mensagem = "Saldo insuficiente para levantar esse valor.";
            } else {
                PreparedStatement ps = conn.prepareStatement("UPDATE carteiras SET saldo = saldo - ? WHERE id = ?");
                ps.setDouble(1, valor);
                ps.setInt(2, carteiraId);
                ps.executeUpdate();
                ps.close();

                PreparedStatement psAud = conn.prepareStatement(
                        "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES ('RETIRAR', ?, ?, NULL, ?, ?)"
                );
                psAud.setDouble(1, valor);
                psAud.setInt(2, carteiraId);
                psAud.setInt(3, userId);
                psAud.setString(4, "Levantamento de saldo pelo utilizador.");
                psAud.executeUpdate();
                psAud.close();
                mensagem = "Saldo levantado.";
            }
        }
    }
    conn.commit();
} catch (Exception e) {
    conn.rollback();
    mensagem = "Erro: " + e.getMessage();
} finally {
    conn.setAutoCommit(true);
}

PreparedStatement psDados = conn.prepareStatement("SELECT id, nome, saldo FROM carteiras WHERE utilizador_id = ?");
psDados.setInt(1, userId);
ResultSet rsDados = psDados.executeQuery();
rsDados.next();
int carteiraAtual = rsDados.getInt("id");
%>
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>FelixUberShop - Carteira</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260517">
</head>
<body>
    <%@ include file="header.html" %>

    <main class="page-content">
        <section class="card">
            <h2>Carteira</h2>
            <% if (!mensagem.isEmpty()) { %>
                <p class="login-success"><%= h(mensagem) %></p>
            <% } %>
            <p class="saldo-destaque"><%= String.format("%.2f €", rsDados.getDouble("saldo")) %></p>
            <form method="post" class="toolbar">
                <input type="number" min="0.01" step="0.01" name="valor" placeholder="Valor" required>
                <button type="submit" name="operacao" value="ADICIONAR">Adicionar</button>
                <button type="submit" name="operacao" value="RETIRAR">Retirar</button>
            </form>
        </section>

        <section class="card">
            <h2>Movimentos</h2>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr><th>Data</th><th>Operação</th><th>Valor</th><th>Descrição</th></tr>
                    </thead>
                    <tbody>
                    <%
                    PreparedStatement psAud = conn.prepareStatement(
                            "SELECT data_operacao, operacao, valor, descricao FROM auditoria_carteira " +
                            "WHERE carteira_origem_id = ? OR carteira_destino_id = ? ORDER BY data_operacao DESC"
                    );
                    psAud.setInt(1, carteiraAtual);
                    psAud.setInt(2, carteiraAtual);
                    ResultSet rsAud = psAud.executeQuery();
                    while (rsAud.next()) {
                    %>
                        <tr>
                            <td><%= h(rsAud.getString("data_operacao")) %></td>
                            <td><%= h(rsAud.getString("operacao")) %></td>
                            <td><%= String.format("%.2f €", rsAud.getDouble("valor")) %></td>
                            <td><%= h(rsAud.getString("descricao")) %></td>
                        </tr>
                    <% } rsAud.close(); psAud.close(); %>
                    </tbody>
                </table>
            </div>
        </section>
    </main>

    <%@ include file="footer.html" %>
</body>
</html>
<%
rsDados.close();
psDados.close();
conn.close();
%>
