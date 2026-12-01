*** Settings ***
Documentation    Validação de entrada orientada a dados: cada linha de data/payloads_login.csv vira um teste.
...              Todos os payloads devem ser recusados com 400 antes de chegar ao banco.
...              Payloads só para ambiente local e autorizado, nunca contra sistema real.

Library          DataDriver    file=../../data/payloads_login.csv    encoding=utf_8    dialect=excel
Resource         ../../resources/base.resource

Suite Setup      Criar Sessão ServeRest
Test Template    Login Deve Recusar O E-mail

Test Tags        seguranca    entrada


*** Test Cases ***
Login recusa ${email}    placeholder


*** Keywords ***
Login Deve Recusar O E-mail
    [Documentation]    Envia o payload no campo email e espera 400.
    [Arguments]    ${email}
    VAR    &{corpo}=    email=${email}    password=qualquer
    ${resp}=    Fazer Login    ${corpo}
    Status Should Be    400    ${resp}
