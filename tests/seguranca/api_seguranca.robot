*** Settings ***
Documentation    Testes básicos de segurança na API da ServeRest, mapeados ao OWASP API Security Top 10 2023.
...              Os testes com a tag "achado" falham de propósito: mostram vulnerabilidades reais da ServeRest,
...              que é uma aplicação de estudo. Para uma execução só com os testes que devem passar: --exclude achado

Resource         ../../resources/base.resource

Suite Setup      Criar Sessão ServeRest

Test Tags        seguranca


*** Test Cases ***
Requisição sem token é recusada
    [Documentation]    API2, autenticação quebrada: rota protegida sem token responde 401.
    [Tags]    api2    seg-01
    ${produto}=    Gerar Produto
    ${resp}=    Cadastrar Produto    ${produto}
    Status Should Be    401    ${resp}

Token adulterado é recusado
    [Documentation]    API2, autenticação quebrada: token inventado responde 401.
    [Tags]    api2    seg-02
    ${produto}=    Gerar Produto
    ${resp}=    Cadastrar Produto    ${produto}    token=Bearer token.adulterado.invalido
    Status Should Be    401    ${resp}

Usuário comum não cadastra produto
    [Documentation]    API5, autorização quebrada em nível de função: rota de administrador responde 403.
    [Tags]    api5    seg-03
    ${token}=    Autenticar Como    administrador=false
    ${produto}=    Gerar Produto
    ${resp}=    Cadastrar Produto    ${produto}    token=${token}
    Status Should Be    403    ${resp}

Login rejeita objeto no lugar de texto
    [Documentation]    Validação de entrada: o operador $ne é um padrão de injeção NoSQL e deve dar 400.
    [Tags]    entrada    seg-04
    VAR    &{operador}=    $ne=${None}
    VAR    &{corpo}=    email=${operador}    password=qualquer
    ${resp}=    Fazer Login    ${corpo}
    Status Should Be    400    ${resp}

Listagem de usuários não expõe senha
    [Documentation]    API3, exposição de propriedade sensível. ACHADO: a ServeRest devolve o campo password.
    [Tags]    api3    achado    seg-05
    ${resp}=    Listar Usuários
    VAR    ${usuarios}=    ${resp.json()}[usuarios]
    FOR    ${usuario}    IN    @{usuarios}
        Dictionary Should Not Contain Key    ${usuario}    password
    END

Cabeçalhos de segurança presentes
    [Documentation]    API8, configuração de segurança. Passa na porta 3000 e falha na versão --nosec (porta 3001).
    [Tags]    api8    seg-06
    ${resp}=    Listar Produtos
    Should Be Equal    ${resp.headers}[X-Content-Type-Options]    nosniff
    Should Be Equal    ${resp.headers}[X-Frame-Options]    SAMEORIGIN
    Dictionary Should Not Contain Key    ${resp.headers}    X-Powered-By

Usuário sem token não se promove a administrador
    [Documentation]    API5 e API1, autorização quebrada. ACHADO: PUT /usuarios/{id} não pede token,
    ...    então qualquer pessoa transforma um usuário comum em administrador.
    [Tags]    api5    api1    achado    seg-07
    ${usuario}=    Gerar Usuário    administrador=false
    ${id}=    Cadastrar Usuário    ${usuario}
    Set To Dictionary    ${usuario}    administrador=true
    ${resp}=    Editar Usuário    ${id}    ${usuario}
    Status Should Be    401    ${resp}
