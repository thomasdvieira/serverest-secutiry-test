*** Settings ***
Documentation    Validação de entrada: o login deve recusar com 400 um e-mail que não é e-mail.
...
...              Como ler esta suíte: o Test Template diz qual palavra-chave cada teste executa.
...              Cada teste da tabela só informa o nome, as tags e o valor enviado no campo email.
...              Para criar um teste novo, copie um bloco e troque o nome, o ID e o valor.
...
...              Payloads só para ambiente local e autorizado, nunca contra sistema real.

Resource         ../../resources/base.resource

Suite Setup      Criar Sessão ServeRest
Test Template    Login Deve Recusar O E-mail

Test Tags        seguranca    entrada


*** Test Cases ***    E-MAIL ENVIADO
Injeção de SQL: condição sempre verdadeira
    [Documentation]    Tenta transformar a consulta em sempre verdadeira e entrar sem senha.
    [Tags]             seg-10
    ' OR '1'='1

Injeção de SQL: comentário no fim
    [Documentation]    Tenta comentar o resto da consulta, que é onde a senha seria conferida.
    [Tags]             seg-11
    admin@qa.com'--

Script no e-mail
    [Documentation]    XSS: se o valor for guardado e voltar para uma tela, o script roda no navegador.
    [Tags]             seg-12
    <script>alert(1)</script>@qa.com

Operador NoSQL enviado como texto
    [Documentation]    Operador do MongoDB que tenta trocar "igual a" por "maior que vazio".
    [Tags]             seg-13
    {"$gt": ""}

Caminho de arquivo
    [Documentation]    Tenta navegar pelas pastas do servidor até um arquivo do sistema.
    [Tags]             seg-14
    ../../etc/passwd

E-mail vazio
    [Documentation]    Campo obrigatório sem valor.
    [Tags]             seg-15
    ${EMPTY}


*** Keywords ***
Login Deve Recusar O E-mail
    [Documentation]    Envia o valor no campo email do login e espera 400 (requisição recusada).
    [Arguments]    ${email}
    VAR    &{corpo}=    email=${email}    password=qualquer
    ${resp}=    Fazer Login    ${corpo}
    Status Should Be    400    ${resp}
