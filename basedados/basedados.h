<%@ page import="java.sql.*" %>
<%!
/* Ligação JDBC mínima à base de dados do projeto. */
public Connection dbConnect() throws SQLException {
    return DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/felixubershop",
            "root",
            ""
    );
}
%>
