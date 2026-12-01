*** Settings ***
Documentation    Configuração comum a todas as suítes: bibliotecas, sessão HTTP e endereço da API.
...              O endereço vem do arquivo de ambiente passado com -V (environments/local.py).

Library          Collections
Library          RequestsLibrary
Resource         data/massa.resource
Resource         services/login.resource
Resource         services/usuarios.resource
Resource         services/produtos.resource


*** Variables ***
${BASE_URL}    http://localhost:3000


*** Keywords ***
Criar Sessão ServeRest
    [Documentation]    Abre a sessão "serverest" usada por todas as palavras-chave de serviço.
    Create Session    serverest    ${BASE_URL}    disable_warnings=${True}
