*** Settings ***
Documentation    Serviço /usuarios: cadastro, consulta e edição de usuários.

Library          RequestsLibrary


*** Keywords ***
Cadastrar Usuário
    [Documentation]    Cadastra o usuário e devolve o _id criado.
    [Arguments]    ${usuario}
    ${resp}=    POST On Session    serverest    /usuarios    json=${usuario}    expected_status=201
    RETURN    ${resp.json()}[_id]

Listar Usuários
    [Documentation]    Devolve a resposta de GET /usuarios.
    ${resp}=    GET On Session    serverest    /usuarios    expected_status=200
    RETURN    ${resp}

Buscar Usuário
    [Documentation]    Devolve o usuário com o _id informado.
    [Arguments]    ${id}
    ${resp}=    GET On Session    serverest    /usuarios/${id}    expected_status=200
    RETURN    ${resp.json()}

Editar Usuário
    [Documentation]    Envia PUT /usuarios/{id}. Sem token, como qualquer pessoa na internet faria.
    [Arguments]    ${id}    ${usuario}
    ${resp}=    PUT On Session    serverest    /usuarios/${id}    json=${usuario}    expected_status=any
    RETURN    ${resp}
