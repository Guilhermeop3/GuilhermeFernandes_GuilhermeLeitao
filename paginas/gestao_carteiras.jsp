<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Funcionários e administradores podem consultar e ajustar carteiras de clientes. */
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
String perfil = (String) session.getAttribute("perfil");
if (!"FUNCIONARIO".equals(perfil) && !"ADMIN".equals(perfil)) {
    response.sendRedirect("index.jsp");
    return;
}
int userId = (Integer) session.getAttribute("user_id");
Connection conn = dbConnect();
String mensagem = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
    int carteiraId = inteiro(request.getParameter("carteira_id"), 0);
    double valor = decimal(request.getParameter("valor"), 0);
    String operacao = request.getParameter("operacao");
    if (valor > 0 && carteiraId > 0) {
        if ("ADICIONAR".equals(operacao)) {
            PreparedStatement psSaldo = conn.prepareStatement("UPDATE carteiras SET saldo = saldo + ? WHERE id = ?");
            psSaldo.setDouble(1, valor);
            psSaldo.setInt(2, carteiraId);
            psSaldo.executeUpdate();
            psSaldo.close();

            PreparedStatement psAud = conn.prepareStatement(
                    "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES (?, ?, ?, ?, ?, ?)"
            );
            psAud.setString(1, "GESTAO_ADICIONAR");
            psAud.setDouble(2, valor);
            psAud.setNull(3, Types.INTEGER);
            psAud.setInt(4, carteiraId);
            psAud.setInt(5, userId);
            psAud.setString(6, "Operação de gestão de carteira.");
            psAud.executeUpdate(); psAud.close();
            mensagem = "Carteira atualizada.";
        } else if ("RETIRAR".equals(operacao)) {
            PreparedStatement psSaldo = conn.prepareStatement("UPDATE carteiras SET saldo = saldo - ? WHERE id = ? AND saldo >= ?");
            psSaldo.setDouble(1, valor);
            psSaldo.setInt(2, carteiraId);
            psSaldo.setDouble(3, valor);
            int linhas = psSaldo.executeUpdate();
            psSaldo.close();

            if (linhas > 0) {
                PreparedStatement psAud = conn.prepareStatement(
                        "INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES (?, ?, ?, ?, ?, ?)"
                );
                psAud.setString(1, "GESTAO_RETIRAR");
                psAud.setDouble(2, valor);
                psAud.setInt(3, carteiraId);
                psAud.setNull(4, Types.INTEGER);
                psAud.setInt(5, userId);
                psAud.setString(6, "Operação de gestão de carteira.");
                psAud.executeUpdate();
                psAud.close();
                mensagem = "Carteira atualizada.";
            } else {
                mensagem = "Saldo insuficiente.";
            }
        }
    } else {
        mensagem = "Valor inválido.";
    }
}
PreparedStatement psLista = conn.prepareStatement(
        "SELECT c.id, c.nome, c.saldo, u.nome AS utilizador, u.username FROM carteiras c LEFT JOIN utilizadores u ON u.id = c.utilizador_id ORDER BY c.tipo DESC, u.nome"
);
ResultSet rs = psLista.executeQuery();
%>
<!DOCTYPE html>
<html lang="pt">
<head><meta charset="UTF-8"><title>FelixUberShop - Gestão de Carteiras</title><link rel="stylesheet" href="<%= request.getContextPath() %>/paginas/style.css?v=20260609e"></head>
<body><%@ include file="header.html" %>
<main class="page-content">
    <section class="card">
        <h2>Gestão de Carteiras</h2>
        <% if (!mensagem.isEmpty()) { %><p class="login-success"><%= h(mensagem) %></p><% } %>
        <div class="table-wrap"><table><thead><tr><th>Carteira</th><th>Utilizador</th><th>Saldo</th><th>Operação</th></tr></thead><tbody>
        <% while (rs.next()) { %>
            <tr>
                <td><%= h(rs.getString("nome")) %></td>
                <td><%= h(rs.getString("utilizador")) %> <small><%= h(rs.getString("username")) %></small></td>
                <td><%= String.format("%.2f €", rs.getDouble("saldo")) %></td>
                <td>
                    <form method="post" class="inline-form">
                        <input type="hidden" name="carteira_id" value="<%= rs.getInt("id") %>">
                        <input type="number" step="0.01" min="0.01" name="valor" required>
                        <button name="operacao" value="ADICIONAR" type="submit">Adicionar</button>
                        <button name="operacao" value="RETIRAR" type="submit">Retirar</button>
                    </form>
                </td>
            </tr>
        <% } %>
        </tbody></table></div>
    </section>
</main>
<%@ include file="footer.html" %></body></html>
<% rs.close(); psLista.close(); conn.close(); %>
