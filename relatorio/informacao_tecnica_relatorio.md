# Informacao tecnica para o relatorio - FelixUberShop

Este documento serve como base para criar o relatorio final do projeto FelixUberShop. Deve ser usado em conjunto com o enunciado e com o codigo fonte da aplicacao.

## Identificacao do projeto

- Nome da aplicacao: FelixUberShop
- Tema: site de gestao de encomendas de uma mercearia online
- Tecnologias principais: JSP, MySQL, HTML, CSS, JDBC
- Servidor aplicacional: Apache Tomcat
- Base de dados: MySQL, base `felixubershop`
- Estrutura principal:
  - `basedados/`: scripts SQL e modulo de ligacao a base de dados
  - `paginas/`: paginas JSP, cabecalho, rodape e CSS
  - `WEB-INF/`: configuracao web e biblioteca JDBC
  - `relatorio/`: pasta reservada ao relatorio final em PDF

## Objetivo da aplicacao

A aplicacao implementa um sistema web para uma mercearia online, permitindo a visitantes consultar informacao publica, a clientes gerir conta, saldo e encomendas, a funcionarios gerir operacoes da loja e a administradores gerir produtos, utilizadores e promocoes.

O sistema usa sessoes para distinguir os perfis de utilizador e controlar o acesso as paginas protegidas.

## Perfis de utilizador

### Visitante

Utilizador nao autenticado. Pode:

- consultar a pagina inicial;
- consultar lojas;
- consultar produtos, horarios e precos;
- registar uma conta de cliente;
- fazer login.

Nao pode:

- consultar promocoes;
- criar encomendas;
- gerir carteira;
- aceder a areas de gestao.

### Cliente

Utilizador autenticado com perfil `CLIENTE`. Pode:

- consultar promocoes ativas;
- consultar produtos;
- criar encomendas;
- consultar as suas encomendas;
- editar observacoes das suas encomendas;
- cancelar encomendas;
- consultar saldo;
- adicionar saldo;
- levantar saldo;
- editar dados pessoais;
- fazer logout.

### Funcionario

Utilizador autenticado com perfil `FUNCIONARIO`. Pode:

- consultar e gerir encomendas;
- consultar carteiras;
- adicionar ou retirar saldo de carteiras de clientes;
- consultar auditoria de movimentos de carteira;
- editar dados pessoais.

### Administrador

Utilizador autenticado com perfil `ADMIN`. Pode:

- executar as funcionalidades de gestao partilhadas com funcionarios;
- gerir produtos;
- gerir promocoes;
- gerir utilizadores;
- editar dados pessoais.

## Utilizadores de teste

| Perfil | Username | Password |
| --- | --- | --- |
| Cliente | `cliente` | `cliente` |
| Funcionario | `funcionario` | `funcionario` |
| Administrador | `admin` | `admin` |

As passwords sao guardadas em `utilizadores.password_hash` com SHA-256.

## Arquitetura geral

A aplicacao segue uma estrutura simples baseada em JSP:

- cada pagina JSP trata a apresentacao e a logica especifica da funcionalidade;
- a ligacao a base de dados e centralizada em `basedados/basedados.h`;
- funcoes auxiliares comuns estao em `paginas/funcoes.jsp`;
- o cabecalho comum esta em `paginas/header.html`;
- o rodape comum esta em `paginas/footer.html`;
- os estilos estao em `paginas/style.css`;
- o ficheiro `WEB-INF/web.xml` define `paginas/index.jsp` como pagina inicial.

### Ligacao a base de dados

O modulo `basedados/basedados.h` contem a funcao `dbConnect()`, que cria a ligacao JDBC:

- host: `localhost`
- porta: `3306`
- base de dados: `felixubershop`
- utilizador: `root`
- password: vazia

Esta decisao cumpre o requisito de concentrar o acesso ao MySQL no modulo `basedados.h`.

### Seguranca e controlo de acesso

O login e validado em `paginas/validar_login.jsp`:

- so aceita pedidos `POST`;
- calcula SHA-256 da password enviada;
- consulta `utilizadores` com `username`, `password_hash` e `ativo = TRUE`;
- se as credenciais forem validas, grava em sessao:
  - `user_id`
  - `nome`
  - `username`
  - `perfil`

As paginas protegidas verificam a sessao no inicio e redirecionam para `login.jsp` ou `index.jsp` quando o perfil nao tem permissao.

Exemplos:

- `carteira.jsp`: apenas clientes.
- `gestao_carteiras.jsp`: funcionarios e administradores.
- `gestao_produtos.jsp`: apenas administradores.
- `gestao_promocoes.jsp`: apenas administradores.
- `gestao_utilizadores.jsp`: apenas administradores.
- `promocoes.jsp`: apenas clientes autenticados.

O logout e feito em `paginas/logout.jsp`, que invalida a sessao.

### Sanitizacao e formularios

O ficheiro `paginas/funcoes.jsp` inclui:

- `h(String valor)`: escapa texto antes de apresentar em HTML;
- `sha256(String valor)`: calcula hash SHA-256;
- `inteiro(String valor, int padrao)`: conversao segura para inteiros;
- `decimal(String valor, double padrao)`: conversao segura para decimais.

As operacoes SQL usam `PreparedStatement`, reduzindo o risco de injecao SQL nos valores vindos dos formularios.

## Funcionalidades implementadas

### Site basico

Ficheiros principais:

- `paginas/index.jsp`
- `paginas/lojas.jsp`
- `paginas/produtos.jsp`
- `paginas/header.html`
- `paginas/footer.html`
- `paginas/style.css`

Implementa pagina inicial com dados da mercearia, localizacao, contactos, horarios, consulta de lojas e consulta de produtos.

### Produtos

Ficheiro principal: `paginas/produtos.jsp`

Funcionalidades:

- listagem de produtos ativos;
- pesquisa por nome ou categoria;
- ordenacao por nome, preco ascendente, preco descendente ou categoria;
- consulta acessivel a visitantes e utilizadores autenticados;
- criacao de encomendas para clientes autenticados.

Ficheiro de administracao: `paginas/gestao_produtos.jsp`

Funcionalidades de admin:

- criar produto;
- alterar produto;
- ativar/inativar produto;
- consultar produtos;
- ordenar por nome, preco ou categoria.

### Promocoes

Ficheiros principais:

- `paginas/promocoes.jsp`
- `paginas/gestao_promocoes.jsp`
- `paginas/index.jsp`

Decisao importante:

- as promocoes nao sao publicas para visitantes, funcionarios ou administradores;
- `promocoes.jsp` exige login com perfil `CLIENTE`;
- a pagina inicial apenas mostra promocoes a clientes autenticados;
- cada promocao fica associada a uma conta atraves de `promocoes.utilizador_id`.

Funcionalidades de admin:

- criar promocao;
- alterar promocao;
- ativar/inativar promocao;
- consultar promocoes;
- ver a conta associada a cada promocao.

### Registo de cliente

Ficheiros principais:

- `paginas/registo.jsp`
- `paginas/validar_registo.jsp`

Fluxo:

1. visitante preenche nome, username e password;
2. o sistema valida campos obrigatorios;
3. verifica se o username ja existe;
4. cria utilizador com perfil `CLIENTE`;
5. cria carteira inicial para o novo cliente;
6. redireciona para login com mensagem de sucesso.

### Login e logout

Ficheiros principais:

- `paginas/login.jsp`
- `paginas/validar_login.jsp`
- `paginas/logout.jsp`

O login usa sessoes e password com hash SHA-256. O logout invalida a sessao.

### Dados pessoais

Ficheiro principal: `paginas/editar_perfil.jsp`

Funcionalidades:

- consultar dados pessoais do utilizador autenticado;
- editar nome, email, telefone e morada;
- alterar password se for indicado novo valor;
- atualizar nome em sessao quando o perfil e editado.

Disponivel para cliente, funcionario e administrador.

### Carteira do cliente

Ficheiro principal: `paginas/carteira.jsp`

Funcionalidades:

- consultar saldo;
- adicionar saldo;
- levantar saldo;
- validar saldo suficiente antes de levantar;
- registar auditoria das operacoes.

Operacoes registadas:

- `ADICIONAR`
- `RETIRAR`

### Carteira FelixUberShop

Criada no SQL de inicializacao:

- tabela: `carteiras`
- nome: `Carteira FelixUberShop`
- tipo: `LOJA`
- sem utilizador associado (`utilizador_id = NULL`)

Esta carteira recebe pagamentos de encomendas e devolve valores em cancelamentos.

### Encomendas

Ficheiro principal: `paginas/encomendas.jsp`

Criacao de encomendas:

- feita a partir de `paginas/produtos.jsp` por clientes autenticados;
- o cliente seleciona produtos e quantidades;
- o sistema calcula o total;
- verifica stock;
- verifica saldo da carteira do cliente;
- cria registo em `encomendas`;
- cria linhas em `encomenda_linhas`;
- reduz stock dos produtos;
- transfere saldo da carteira do cliente para a carteira FelixUberShop;
- regista movimento de auditoria.

Identificador unico da encomenda:

- campo `encomendas.codigo`;
- gerado com cliente, data/hora e valor;
- exemplo de formato: `C1-20260609183000-1234`.

Consulta e gestao:

- cliente consulta apenas as suas encomendas;
- funcionario e administrador podem consultar encomendas de todos os clientes;
- funcionario e administrador podem filtrar por cliente;
- encomendas podem ter observacoes editadas;
- encomendas podem ser canceladas.

Cancelamento:

- altera estado para `CANCELADA`;
- devolve saldo ao cliente;
- retira saldo da carteira da loja;
- repoe stock;
- regista movimento de auditoria `REEMBOLSO`.

### Gestao de carteiras

Ficheiro principal: `paginas/gestao_carteiras.jsp`

Disponivel para funcionarios e administradores.

Funcionalidades:

- consultar carteiras;
- adicionar saldo;
- retirar saldo;
- registar auditoria;
- impedir retirada quando o saldo e insuficiente.

### Auditoria

Ficheiro principal: `paginas/auditoria.jsp`

Disponivel para funcionarios e administradores.

Regista movimentos relevantes sobre carteiras:

- carregamento inicial;
- adicao de saldo;
- levantamento;
- pagamento de encomenda;
- reembolso por cancelamento;
- movimentos feitos por funcionarios/admins.

Dados guardados:

- data da operacao;
- tipo de operacao;
- valor;
- carteira de origem;
- carteira de destino;
- utilizador responsavel;
- descricao.

### Gestao de utilizadores

Ficheiro principal: `paginas/gestao_utilizadores.jsp`

Disponivel apenas para administradores.

Funcionalidades:

- criar utilizador;
- alterar nome, email, telefone, morada e perfil;
- alterar password;
- ativar/inativar utilizador;
- consultar utilizadores;
- criar carteira para novos utilizadores.

## Modelo de dados

### Tabela `utilizadores`

Finalidade: guarda contas e perfis de acesso.

Campos:

- `id`: chave primaria.
- `nome`: nome do utilizador.
- `username`: identificador unico de login.
- `password_hash`: hash SHA-256 da password.
- `perfil`: `CLIENTE`, `FUNCIONARIO` ou `ADMIN`.
- `email`: email.
- `telefone`: telefone.
- `morada`: morada.
- `ativo`: indica se a conta pode iniciar sessao.
- `criado_em`: data de criacao.

### Tabela `carteiras`

Finalidade: guarda carteiras de clientes e carteira propria da loja.

Campos:

- `id`: chave primaria.
- `utilizador_id`: utilizador associado, nulo na carteira da loja.
- `nome`: designacao da carteira.
- `saldo`: saldo atual.
- `tipo`: `CLIENTE` ou `LOJA`.
- `ativa`: estado da carteira.

Relacao:

- `carteiras.utilizador_id` referencia `utilizadores.id`.

### Tabela `produtos`

Finalidade: guarda produtos disponiveis para consulta e encomenda.

Campos:

- `id`: chave primaria.
- `nome`: nome do produto.
- `categoria`: categoria.
- `descricao`: descricao.
- `preco`: preco unitario.
- `stock`: quantidade disponivel.
- `ativo`: indica se aparece nas consultas.

### Tabela `promocoes`

Finalidade: guarda informacoes/promocoes dinamicas.

Campos:

- `id`: chave primaria.
- `utilizador_id`: conta que criou/associa a promocao.
- `titulo`: titulo.
- `descricao`: descricao.
- `destaque`: texto curto de destaque, por exemplo `-20%`.
- `data_fim`: validade.
- `ativo`: indica se a promocao esta ativa.

Relacao:

- `promocoes.utilizador_id` referencia `utilizadores.id`.

### Tabela `encomendas`

Finalidade: guarda cabecalho de cada encomenda.

Campos:

- `id`: chave primaria.
- `codigo`: identificador unico da encomenda.
- `cliente_id`: cliente da encomenda.
- `criado_por_id`: utilizador que criou a encomenda.
- `data_encomenda`: data e hora.
- `estado`: `PENDENTE`, `PAGA` ou `CANCELADA`.
- `total`: valor total.
- `observacoes`: observacoes editaveis.

Relacoes:

- `cliente_id` referencia `utilizadores.id`.
- `criado_por_id` referencia `utilizadores.id`.

### Tabela `encomenda_linhas`

Finalidade: guarda os produtos incluidos em cada encomenda.

Campos:

- `id`: chave primaria.
- `encomenda_id`: encomenda associada.
- `produto_id`: produto associado.
- `quantidade`: quantidade comprada.
- `preco_unitario`: preco no momento da compra.

Relacoes:

- `encomenda_id` referencia `encomendas.id`.
- `produto_id` referencia `produtos.id`.

### Tabela `auditoria_carteira`

Finalidade: guarda historico de movimentos financeiros.

Campos:

- `id`: chave primaria.
- `data_operacao`: data e hora da operacao.
- `operacao`: tipo da operacao.
- `valor`: valor movimentado.
- `carteira_origem_id`: carteira de origem.
- `carteira_destino_id`: carteira de destino.
- `utilizador_id`: utilizador que executou a operacao.
- `descricao`: descricao textual.

Relacoes:

- `carteira_origem_id` referencia `carteiras.id`.
- `carteira_destino_id` referencia `carteiras.id`.
- `utilizador_id` referencia `utilizadores.id`.

## Diagrama relacional em texto

Pode ser convertido para imagem no relatorio:

```text
utilizadores (1) ---- (0..1) carteiras
utilizadores (1) ---- (N) promocoes
utilizadores (1) ---- (N) encomendas [cliente_id]
utilizadores (1) ---- (N) encomendas [criado_por_id]
encomendas (1) ---- (N) encomenda_linhas
produtos (1) ---- (N) encomenda_linhas
carteiras (1) ---- (N) auditoria_carteira [origem]
carteiras (1) ---- (N) auditoria_carteira [destino]
utilizadores (1) ---- (N) auditoria_carteira
```

## Diagrama Mermaid sugerido para o modelo relacional

```mermaid
erDiagram
    UTILIZADORES ||--o| CARTEIRAS : possui
    UTILIZADORES ||--o{ PROMOCOES : cria
    UTILIZADORES ||--o{ ENCOMENDAS : cliente
    UTILIZADORES ||--o{ ENCOMENDAS : criado_por
    ENCOMENDAS ||--o{ ENCOMENDA_LINHAS : contem
    PRODUTOS ||--o{ ENCOMENDA_LINHAS : incluido
    CARTEIRAS ||--o{ AUDITORIA_CARTEIRA : origem
    CARTEIRAS ||--o{ AUDITORIA_CARTEIRA : destino
    UTILIZADORES ||--o{ AUDITORIA_CARTEIRA : executa

    UTILIZADORES {
        int id PK
        varchar nome
        varchar username
        char password_hash
        enum perfil
        varchar email
        varchar telefone
        varchar morada
        boolean ativo
        datetime criado_em
    }

    CARTEIRAS {
        int id PK
        int utilizador_id FK
        varchar nome
        decimal saldo
        enum tipo
        boolean ativa
    }

    PRODUTOS {
        int id PK
        varchar nome
        varchar categoria
        varchar descricao
        decimal preco
        int stock
        boolean ativo
    }

    PROMOCOES {
        int id PK
        int utilizador_id FK
        varchar titulo
        varchar descricao
        varchar destaque
        date data_fim
        boolean ativo
    }

    ENCOMENDAS {
        int id PK
        varchar codigo
        int cliente_id FK
        int criado_por_id FK
        datetime data_encomenda
        enum estado
        decimal total
        varchar observacoes
    }

    ENCOMENDA_LINHAS {
        int id PK
        int encomenda_id FK
        int produto_id FK
        int quantidade
        decimal preco_unitario
    }

    AUDITORIA_CARTEIRA {
        int id PK
        datetime data_operacao
        varchar operacao
        decimal valor
        int carteira_origem_id FK
        int carteira_destino_id FK
        int utilizador_id FK
        varchar descricao
    }
```

## Casos de uso sugeridos

### Visitante

- Consultar informacao da mercearia.
- Consultar lojas.
- Consultar produtos.
- Registar conta.
- Efetuar login.

### Cliente

- Consultar promocoes.
- Consultar produtos.
- Criar encomenda.
- Consultar encomendas.
- Editar observacoes da encomenda.
- Cancelar encomenda.
- Consultar saldo.
- Adicionar saldo.
- Levantar saldo.
- Editar dados pessoais.
- Efetuar logout.

### Funcionario

- Consultar encomendas de clientes.
- Editar/cancelar encomendas.
- Gerir saldo de carteiras.
- Consultar auditoria.
- Editar dados pessoais.
- Efetuar logout.

### Administrador

- Gerir produtos.
- Gerir promocoes.
- Gerir utilizadores.
- Gerir carteiras.
- Gerir encomendas.
- Consultar auditoria.
- Editar dados pessoais.
- Efetuar logout.

## Diagrama Mermaid sugerido para casos de uso

```mermaid
flowchart LR
    Visitante[Visitante]
    Cliente[Cliente]
    Funcionario[Funcionario]
    Admin[Administrador]

    UC1[Consultar site basico]
    UC2[Consultar produtos]
    UC3[Registar conta]
    UC4[Login/Logout]
    UC5[Consultar promocoes]
    UC6[Gerir carteira propria]
    UC7[Gerir encomendas proprias]
    UC8[Editar dados pessoais]
    UC9[Gerir carteiras de clientes]
    UC10[Gerir encomendas de clientes]
    UC11[Consultar auditoria]
    UC12[Gerir produtos]
    UC13[Gerir promocoes]
    UC14[Gerir utilizadores]

    Visitante --> UC1
    Visitante --> UC2
    Visitante --> UC3
    Visitante --> UC4

    Cliente --> UC4
    Cliente --> UC5
    Cliente --> UC6
    Cliente --> UC7
    Cliente --> UC8
    Cliente --> UC2

    Funcionario --> UC4
    Funcionario --> UC8
    Funcionario --> UC9
    Funcionario --> UC10
    Funcionario --> UC11

    Admin --> UC4
    Admin --> UC8
    Admin --> UC9
    Admin --> UC10
    Admin --> UC11
    Admin --> UC12
    Admin --> UC13
    Admin --> UC14
```

## Matriz de requisitos

| Requisito | Implementado | Evidencia no projeto |
| --- | --- | --- |
| Site basico da mercearia | Sim | `index.jsp`, `lojas.jsp`, `footer.html` |
| Consulta de produtos, horarios e precos por todos os perfis | Sim | `produtos.jsp`, `lojas.jsp`, `index.jsp` |
| Informacoes/promocoes dinamicas | Sim | `promocoes.jsp`, `gestao_promocoes.jsp`, tabela `promocoes` |
| Registo de cliente | Sim | `registo.jsp`, `validar_registo.jsp` |
| Login/logout com sessoes | Sim | `login.jsp`, `validar_login.jsp`, `logout.jsp` |
| Passwords com hash | Sim | `sha256()` em `funcoes.jsp`, campo `password_hash` |
| Consulta e edicao de dados pessoais | Sim | `editar_perfil.jsp` |
| Gestao de saldo do cliente | Sim | `carteira.jsp` |
| Carteira por cliente | Sim | tabela `carteiras`, criacao no registo |
| Carteira propria da FelixUberShop | Sim | registo `Carteira FelixUberShop` no SQL |
| Pagamento de encomenda por transferencia entre carteiras | Sim | `produtos.jsp` |
| Auditoria de operacoes de carteira | Sim | tabela `auditoria_carteira`, `auditoria.jsp` |
| Encomenda com identificador unico | Sim | campo `codigo` em `encomendas` |
| Consulta/edicao/cancelamento de encomendas | Sim | `encomendas.jsp` |
| Area de gestao para funcionarios e admins | Sim | `gestao_carteiras.jsp`, `encomendas.jsp`, `auditoria.jsp` |
| Gestao de produtos por admin | Sim | `gestao_produtos.jsp` |
| Gestao de utilizadores por admin | Sim | `gestao_utilizadores.jsp` |
| Gestao de promocoes por admin | Sim | `gestao_promocoes.jsp` |
| Perfis visitante/cliente/funcionario/admin | Sim | sessoes e campo `perfil` |
| Scripts `criar_bd.sql` e `apagar_bd.sql` | Sim | pasta `basedados/` |
| Modulo `basedados.h` | Sim | pasta `basedados/` |
| Utilizadores obrigatorios | Sim | inseridos em `criar_bd.sql` |
| Protecao de paginas por perfil | Sim | verificacoes de sessao no inicio das paginas |

## Decisoes e justificacoes tecnicas

### Uso de JSP simples

Foi usada uma estrutura direta em JSP para cumprir o requisito da unidade curricular e manter a aplicacao facil de instalar em Tomcat. Cada pagina corresponde a uma funcionalidade ou area funcional.

### Uso de MySQL

Todos os dados persistentes sao guardados em MySQL, incluindo utilizadores, produtos, promocoes, carteiras, encomendas e auditoria.

### Passwords com hash

As passwords nao sao guardadas em texto claro. O sistema calcula SHA-256 no registo, na gestao de utilizadores e no login.

### PreparedStatement

As queries usam `PreparedStatement` para parametrizar valores vindos dos formularios.

### Ativar/inativar em vez de apagar

Produtos, promocoes e utilizadores usam campo `ativo` e acao de ativar/inativar. Esta opcao evita perder historico e referencias existentes.

### Auditoria financeira

Como a carteira e central para o projeto, cada operacao relevante grava uma linha em `auditoria_carteira`. Isto permite justificar movimentos de saldo e rastrear quem executou cada operacao.

### Promocoes exclusivas do cliente

Foi decidido que promocoes devem estar associadas a uma conta de cliente e nao ser consulta publica nem area de funcionario. Por isso:

- `promocoes.jsp` exige sessao com perfil `CLIENTE`;
- o menu publico, de funcionario e de administrador nao mostra promocoes de consulta;
- a pagina inicial so mostra promocoes a clientes autenticados;
- `promocoes.utilizador_id` identifica a conta associada.

## Fluxos principais para descrever no relatorio

### Fluxo de login

1. Utilizador abre `login.jsp`.
2. Submete username e password.
3. `validar_login.jsp` calcula SHA-256 da password.
4. Consulta a tabela `utilizadores`.
5. Se validar, cria sessao e redireciona para `index.jsp`.
6. Se falhar, volta para `login.jsp?erro=1`.

### Fluxo de registo

1. Visitante abre `registo.jsp`.
2. Submete dados.
3. `validar_registo.jsp` valida campos e username unico.
4. Insere utilizador com perfil `CLIENTE`.
5. Cria carteira associada.
6. Redireciona para login.

### Fluxo de compra

1. Cliente entra em `produtos.jsp`.
2. Seleciona produtos e quantidades.
3. O sistema valida stock e saldo.
4. Cria encomenda e linhas.
5. Atualiza stock.
6. Transfere saldo da carteira do cliente para a carteira FelixUberShop.
7. Regista auditoria.
8. Mostra mensagem de sucesso com codigo da encomenda.

### Fluxo de cancelamento de encomenda

1. Cliente, funcionario ou admin abre `encomendas.jsp`.
2. Escolhe cancelar uma encomenda.
3. O sistema altera estado para `CANCELADA`.
4. Devolve saldo ao cliente.
5. Retira saldo da carteira da loja.
6. Reposiciona stock dos produtos.
7. Regista auditoria de reembolso.

### Fluxo de gestao de promocoes

1. Admin abre `gestao_promocoes.jsp`.
2. Cria promocao com titulo, destaque, validade e descricao.
3. O sistema associa a promocao ao admin autenticado.
4. Admin pode editar ou ativar/inativar promocoes.
5. Clientes autenticados consultam promocoes ativas em `promocoes.jsp`.

## Screenshots recomendados para o relatorio

1. Pagina inicial como visitante.
2. Listagem de produtos com pesquisa/ordenacao.
3. Pagina de login.
4. Registo de cliente.
5. Area de cliente com menu autenticado.
6. Carteira do cliente.
7. Criacao de encomenda em produtos.
8. Lista de encomendas.
9. Gestao de carteiras como funcionario/admin.
10. Auditoria de movimentos.
11. Gestao de produtos.
12. Gestao de promocoes com coluna da conta.
13. Gestao de utilizadores.
14. Edicao de perfil.

## Possivel indice do relatorio

1. Capa
2. Indice
3. Introducao
4. Objetivos do projeto
5. Tecnologias utilizadas
6. Arquitetura da aplicacao
7. Perfis de utilizador
8. Casos de uso
9. Modelo de dados
10. Funcionalidades implementadas
11. Matriz de requisitos
12. Decisoes tecnicas e justificacao
13. Screenshots e demonstracao
14. Duvidas e esclarecimentos
15. Conclusao

## Duvidas e esclarecimentos sugeridos

Caso seja necessario incluir uma seccao de duvidas no relatorio, podem ser indicadas como decisoes tomadas perante aspetos omissos:

- As promocoes foram tratadas como conteudo exclusivo de clientes autenticados, nao como consulta publica anonima nem area de funcionario.
- A anulacao de produtos, promocoes e utilizadores foi implementada por inativacao, para preservar historico.
- As operacoes de saldo foram modeladas com auditoria para permitir rastreabilidade.
- A carteira da loja foi criada como carteira especial sem utilizador associado.
- A consulta publica de produtos foi mantida para cumprir o requisito de acesso por todos os perfis.

## Prompt sugerido para usar no ChatGPT web

Usar algo deste genero:

```text
Vou fornecer o enunciado de um trabalho e um documento tecnico da aplicacao implementada. Quero que escrevas um relatorio academico em portugues europeu, claro e objetivo, cumprindo os requisitos do enunciado: capa, indice, descricao das funcionalidades, matriz de requisitos, casos de uso, modelo de dados com descricao das tabelas, screenshots com legendas a preencher, duvidas/esclarecimentos e conclusao. Nao inventes funcionalidades que nao estejam no documento tecnico. Quando precisares de imagens ou screenshots, deixa placeholders com legenda sugerida.
```
