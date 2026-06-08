<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="../basedados/basedados.h" %>
<%@ include file="funcoes.jsp" %>
<%
/* Esta página só aceita submissões POST vindas do formulário de registo. */
if (!"POST".equalsIgnoreCase(request.getMethod())) {
    response.sendRedirect("registo.jsp");
    return;
}


/* Lê os dados submetidos pelo utilizador. */
String nome = request.getParameter("nome");
String username = request.getParameter("username");
String password = request.getParameter("password");


/* Validação mínima para evitar gravação com campos vazios. */
if (nome == null || username == null || password == null ||
        nome.trim().isEmpty() || username.trim().isEmpty() || password.isEmpty()) {
    response.sendRedirect("registo.jsp?erro=1");
    return;
}


/* Normaliza valores de texto simples. */
nome = nome.trim();
username = username.trim();


/* Abre ligação à base de dados usando exclusivamente o módulo basedados.h. */
Connection conn = dbConnect();


/* Verifica se já existe utilizador com o mesmo username. */
PreparedStatement psExiste = conn.prepareStatement(
        "SELECT id FROM utilizadores WHERE username = ?"
);
psExiste.setString(1, username);
ResultSet rsExiste = psExiste.executeQuery();


/* Se já existir username, volta ao registo com erro. */
if (rsExiste.next()) {
    rsExiste.close();
    psExiste.close();
    conn.close();
    response.sendRedirect("registo.jsp?erro=2");
    return;
}

rsExiste.close();
psExiste.close();


/* Insere o novo utilizador sempre com perfil CLIENTE e password com hash. */
PreparedStatement psInserir = conn.prepareStatement(
        "INSERT INTO utilizadores (nome, username, password_hash, perfil) VALUES (?, ?, ?, 'CLIENTE')",
        Statement.RETURN_GENERATED_KEYS
);
psInserir.setString(1, nome);
psInserir.setString(2, username);
psInserir.setString(3, sha256(password));
psInserir.executeUpdate();

/* Cria a carteira do novo cliente. */
ResultSet rsNovo = psInserir.getGeneratedKeys();
if (rsNovo.next()) {
    int novoId = rsNovo.getInt(1);
    PreparedStatement psCarteira = conn.prepareStatement(
            "INSERT INTO carteiras (utilizador_id, nome, saldo, tipo) VALUES (?, ?, 0.00, 'CLIENTE')"
    );
    psCarteira.setInt(1, novoId);
    psCarteira.setString(2, "Carteira " + nome);
    psCarteira.executeUpdate();
    psCarteira.close();
}
rsNovo.close();

/* Fecha recursos e redireciona para login sem autenticar automaticamente. */
psInserir.close();
conn.close();
response.sendRedirect("login.jsp?registo=1");
%>
