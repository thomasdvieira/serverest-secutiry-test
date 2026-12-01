*** Settings ***
Documentation    Massa de dados: gera usuários e produtos únicos a cada execução.

Library          FakerLibrary    locale=pt_BR


*** Keywords ***
Gerar Usuário
    [Documentation]    Devolve um usuário novo, comum ou administrador.
    [Arguments]    ${administrador}=false
    ${nome}=    FakerLibrary.Name
    ${email}=    FakerLibrary.Email
    ${senha}=    FakerLibrary.Password    length=12
    VAR    &{usuario}=    nome=${nome}    email=${email}    password=${senha}    administrador=${administrador}
    RETURN    ${usuario}

Gerar Produto
    [Documentation]    Devolve um produto com nome único.
    ${nome}=    FakerLibrary.Uuid 4
    ${preco}=    FakerLibrary.Random Int    min=1    max=999
    VAR    &{produto}=    nome=Produto ${nome}    preco=${preco}    descricao=Produto de teste    quantidade=${1}
    RETURN    ${produto}
