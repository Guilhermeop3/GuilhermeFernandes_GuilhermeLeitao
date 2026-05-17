<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
/* Termina a sessão atual para efetuar logout. */
session.invalidate();

/* Regressa ao formulário de login após terminar a sessão. */
response.sendRedirect("login.jsp");
%>
