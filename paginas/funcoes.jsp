<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%!
/* Escapa texto apresentado em HTML para evitar injeção de marcação. */
public String h(String valor) {
    if (valor == null) {
        return "";
    }
    return valor
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
}

/* Calcula SHA-256 para guardar e validar passwords sem texto claro. */
public String sha256(String valor) throws Exception {
    MessageDigest digest = MessageDigest.getInstance("SHA-256");
    byte[] hash = digest.digest(valor.getBytes(StandardCharsets.UTF_8));
    StringBuilder hex = new StringBuilder();
    for (byte b : hash) {
        hex.append(String.format("%02x", b));
    }
    return hex.toString();
}

/* Converte valores numéricos vindos de formulários com validação simples. */
public int inteiro(String valor, int padrao) {
    try {
        return Integer.parseInt(valor);
    } catch (Exception e) {
        return padrao;
    }
}

/* Converte valores decimais vindos de formulários com validação simples. */
public double decimal(String valor, double padrao) {
    try {
        return Double.parseDouble(valor.replace(",", "."));
    } catch (Exception e) {
        return padrao;
    }
}
%>
