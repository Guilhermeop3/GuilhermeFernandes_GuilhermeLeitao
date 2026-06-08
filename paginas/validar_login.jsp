<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Esta página só aceita submissões POST vindas do formulário de login. */
if (!"POST".equalsIgnoreCase(request.getMethod())) {
    response.sendRedirect("login.jsp");
    return;
}

/* Lê os dados submetidos pelo utilizador. */
String username = request.getParameter("username");
String password = request.getParameter("password");

/* Validação mínima para evitar consulta com campos vazios. */
if (username == null || password == null || username.isEmpty() || password.isEmpty()) {
    response.sendRedirect("login.jsp?erro=1");
    return;
}

/* Abre ligação à base de dados usando basedados.h */
Connection conn = dbConnect();

/* Consulta preparada para validar credenciais e prevenir SQL Injection. */
PreparedStatement ps = conn.prepareStatement(
        "SELECT id, nome, username, perfil FROM utilizadores WHERE username = ? AND password_hash = ? AND ativo = TRUE"
);
ps.setString(1, username);
ps.setString(2, sha256(password));
ResultSet rs = ps.executeQuery();

/* Se encontrar utilizador, grava dados na sessão e redireciona para a página inicial. */
if (rs.next()) {
    session.setAttribute("user_id", rs.getInt("id"));
    session.setAttribute("nome", rs.getString("nome"));
    session.setAttribute("username", rs.getString("username"));
    session.setAttribute("perfil", rs.getString("perfil"));

    rs.close();
    ps.close();
    conn.close();

    response.sendRedirect("index.jsp");
    return;
}

/* Se não existir correspondência, fecha recursos e volta ao formulário com erro. */
rs.close();
ps.close();
conn.close();
response.sendRedirect("login.jsp?erro=1");
%>
