*** Settings ***
Documentation    Serviço /produtos: listagem e cadastro de produtos.

Library          RequestsLibrary


*** Keywords ***
Listar Produtos
    [Documentation]    Devolve a resposta de GET /produtos.
    ${resp}=    GET On Session    serverest    /produtos    expected_status=200
    RETURN    ${resp}

Cadastrar Produto
    [Documentation]    Envia POST /produtos com o token informado e devolve a resposta, sem validar o status.
    ...    Sem token, a requisição vai sem o cabeçalho Authorization.
    [Arguments]    ${produto}    ${token}=${None}
    VAR    &{headers}=    &{EMPTY}
    IF    $token is not None
        Set To Dictionary    ${headers}    Authorization=${token}
    END
    ${resp}=    POST On Session    serverest    /produtos    json=${produto}    headers=${headers}
    ...    expected_status=any
    RETURN    ${resp}
