# ServeRest Security Test

Projeto de prática do **encontro 3 do Módulo 06 (Performance e Segurança)**: testes básicos de segurança em API com
Robot Framework, contra a ServeRest rodando localmente no Docker. Cada teste está mapeado a uma categoria do
[OWASP API Security Top 10 2023](https://owasp.org/API-Security/editions/2023/en/0x11-t10/).

> Regras de conduta: os testes e payloads deste projeto são para a **ServeRest local**. Nunca rode contra a
> ServeRest online nem contra qualquer sistema sem autorização formal.

## Pré-requisitos

- Docker Desktop
- Python 3.9 ou mais novo (o Robocop 9 exige 3.10 ou mais novo)

## Preparar o ambiente

```bash
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt    # ou requirements-dev.txt, que inclui o Robocop
```

Subir a ServeRest (porta 3000):

```bash
docker compose up -d
```

Subir também a versão **sem proteções** (`--nosec`, porta 3001), usada para provar que o teste de cabeçalhos detecta
o problema:

```bash
docker compose --profile nosec up -d
```

No Mac com chip Apple a imagem roda emulada (amd64): espere cerca de 40 s até `http://localhost:3000/produtos` responder.

## Executar

Tudo, contra a ServeRest normal:

```bash
robot -V environments/local.py -d results tests
```

Só os testes que devem passar (sem os achados):

```bash
robot -V environments/local.py -d results --exclude achado tests
```

O teste de cabeçalhos contra a versão `--nosec` (deve falhar):

```bash
robot -V environments/nosec.py -d results -t "Cabeçalhos de segurança presentes" tests
```

Uma categoria do OWASP pela tag:

```bash
robot -V environments/local.py -d results -i api2 tests
```

## O que cada teste verifica

| ID | Teste | OWASP | Resultado esperado |
|---|---|---|---|
| SEG-01 | Requisição sem token é recusada | API2 | Passa: 401 |
| SEG-02 | Token adulterado é recusado | API2 | Passa: 401 |
| SEG-03 | Usuário comum não cadastra produto | API5 | Passa: 403 |
| SEG-04 | Login rejeita objeto no lugar de texto (`$ne`, injeção NoSQL) | Entrada | Passa: 400 |
| SEG-05 | Listagem de usuários não expõe senha | API3 | **Falha: achado real**, `GET /usuarios` devolve `password` |
| SEG-06 | Cabeçalhos de segurança presentes | API8 | Passa na porta 3000, **falha** na 3001 (`--nosec`) |
| SEG-07 | Usuário sem token não se promove a administrador | API5 e API1 | **Falha: achado real**, `PUT /usuarios/{id}` aceita sem token |
| SEG-10 a 15 | Login recusa payloads de `data/payloads_login.csv` (DataDriver) | Entrada | Passam: 400 |

Os testes com a tag `achado` falham de propósito. Um teste de segurança que falha é um **defeito a registrar**, com a
requisição, a resposta e a categoria OWASP como evidência.

Resultado de referência (MacBook M1, ServeRest emulada): `13 tests, 11 passed, 2 failed`; com `--exclude achado`,
`11 tests, 11 passed`.

## Estrutura

```
serverest-security-test/
├── docker-compose.yml            ServeRest normal (3000) e --nosec (3001, perfil nosec)
├── environments/                 Um arquivo de variáveis por ambiente, passado com -V
│   ├── local.py
│   └── nosec.py
├── data/
│   └── payloads_login.csv        Payloads de validação de entrada (DataDriver)
├── resources/
│   ├── base.resource             Bibliotecas, BASE_URL e a sessão "serverest"
│   ├── data/massa.resource       Usuários e produtos únicos com FakerLibrary
│   └── services/                 Uma resource por rota: só aqui ficam os endpoints
│       ├── login.resource
│       ├── usuarios.resource
│       └── produtos.resource
└── tests/seguranca/
    ├── api_seguranca.robot       SEG-01 a SEG-07
    └── validacao_entrada.robot   SEG-10 a SEG-15, orientado a dados
```

As mesmas regras dos módulos anteriores: endpoints só em `resources/services` (como os localizadores só em
`resources/pages`), massa de dados gerada em `resources/data`, ambiente escolhido por `-V`, testes de uma linha de
intenção por passo e tags com a categoria OWASP e o ID do caso.

## Estilo

O código segue o Robocop 9.1.0 (`robocop check` e `robocop format --check` sem apontamentos):

```bash
robocop check .
robocop format --check .
```
