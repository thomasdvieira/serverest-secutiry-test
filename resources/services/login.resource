*** Settings ***
Documentation    Serviço /login: autenticação na ServeRest.

Library          RequestsLibrary


*** Keywords ***
Fazer Login
    [Documentation]    Envia o corpo informado para POST /login e devolve a resposta, sem validar o status.
    [Arguments]    ${corpo}
    ${resp}=    POST On Session    serverest    /login    json=${corpo}    expected_status=any
    RETURN    ${resp}

Autenticar Como
    [Documentation]    Cadastra um usuário novo (comum ou administrador), faz login e devolve o token.
    [Arguments]    ${administrador}=false
    ${usuario}=    Gerar Usuário    administrador=${administrador}
    Cadastrar Usuário    ${usuario}
    VAR    &{credenciais}=    email=${usuario}[email]    password=${usuario}[password]
    ${resp}=    Fazer Login    ${credenciais}
    Status Should Be    200    ${resp}
    RETURN    ${resp.json()}[authorization]
