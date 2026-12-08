# Aplicativo de Monitoramento Ambiental Colaborativo

Projeto da disciplina **Fundamentos de Bancos de Dados** (UFC Quixadá), Etapa 2.

Cidadãos registram ocorrências ambientais (descarte irregular de lixo, desmatamento, poluição de rios), confirmam registros de outros usuários, comentam e organizam ações de preservação. Moderadores acompanham a situação de cada ocorrência e os órgãos públicos recebem os encaminhamentos.

## Equipe

| Integrante | CRUD (tabela) | Pasta |
|---|---|---|
| Matheus Castelo Branco de Oliveira | `acao_preservacao` | `python/app_matheus/` |
| Marcos Vinícius de Morais Maniçoba | `orgao` | `python/app_marcos/` |
| Francisco Tiago de Souza Liberato | `ocorrencia` | `python/app_tiago/` |

## Estrutura do repositório

```
├── README.md
├── sql/
│   ├── database_create.sql        # criação das tabelas, restrições, índice e triggers
│   └── database_insert.sql        # população do banco
├── docs/                    # diagramas ER e relacional, relatório
├── python/
│   ├── requirements.txt
│   ├── app_matheus/         # CRUD de acao_preservacao
│   ├── app_marcos/          # CRUD de TABELA_DO_MARCOS
│   └── app_tiago/           # CRUD de TABELA_DO_TIAGO
├── jdbc-dao/                # material da professora (exemplo em Java)
└── assets/                  # imagens do tutorial da professora
```

## Modelo de dados

O banco tem **13 tabelas**: `usuario`, `categoria`, `localizacao`, `orgao`, `ocorrencia`, `evidencia`, `comentario`, `confirmacao`, `denuncia`, `historico_situacao`, `encaminhamento`, `acao_preservacao` e `participacao`.

- Diagrama ER e esquema relacional: pasta [`docs/`](docs/).
- `evidencia` é entidade fraca: a chave primária é (`id_ocorrencia`, `id`), com `id` de 1 a 5 (no máximo 5 evidências por ocorrência).
- `confirmacao` e `participacao` são tabelas associativas (relacionamentos N:M).

### Regras de integridade além das chaves

| Regra | Onde está |
|---|---|
| Perfil, situação, tipo, motivo e status só aceitam valores fixos | `CHECK` |
| Data do fato não pode ser posterior ao registro | `CHECK` em `ocorrencia` |
| Retorno de encaminhamento não pode ser anterior ao envio | `CHECK` em `encaminhamento` |
| Arquivar uma ocorrência exige justificativa | `CHECK` em `historico_situacao` |
| Só um encaminhamento em aberto por ocorrência e órgão | índice único parcial `ux_encaminhamento_aberto` |
| O autor não pode confirmar a própria ocorrência | trigger `tg_confirmacao_propria` |
| Ocorrência resolvida ou arquivada não aceita comentários | trigger `tg_comentario_aberto` |
| Inscrição só em ação agendada e dentro do limite de participantes | trigger `tg_participacao_valida` |
| Ação com participantes só pode ser excluída depois de cancelada | trigger `tg_acao_delete` |
| Denúncia julgada procedente marca a ocorrência como removida | trigger `tg_denuncia_procedente` |

## Como executar

### 1. Pré-requisitos

- Python 3.10 ou superior
- Um banco PostgreSQL. Duas opções:
  - **Supabase** (nuvem, gratuito): use a conexão **Session pooler** (compatível com IPv4).
  - **PostgreSQL local**.

### 2. Criar o banco

Execute, nesta ordem, no editor SQL do Supabase (ou com `psql` no banco local):

1. `sql/database_create.sql`
2. `sql/database_insert.sql`

### 3. Ambiente Python

```bash
cd python
python -m venv venv
```

Ativar o ambiente:

```bash
# Windows (PowerShell)
venv\Scripts\activate

# Linux / macOS
source venv/bin/activate
```

Instalar as bibliotecas:

```bash
pip install -r requirements.txt
```

### 4. Configurar a conexão

Dentro da pasta do seu CRUD (por exemplo `python/app_matheus/`), copie `.env.example` para `.env` e preencha:

```
DB_HOST=aws-1-us-west-2.pooler.supabase.com
DB_PORT=5432
DB_NAME=postgres
DB_USER=postgres.ID_DO_SEU_PROJETO
DB_PASS=sua_senha_aqui
```

No banco local, use `DB_HOST=localhost`, o usuário `postgres` e o nome do seu banco.

> O arquivo `.env` contém a senha e **nunca** vai para o GitHub (está no `.gitignore`).
> Use uma senha só com letras e números, para não precisar escapar caracteres na conexão.

### 5. Rodar um CRUD

Entre na pasta do CRUD e execute (exemplo com o CRUD de `acao_preservacao`):

```bash
cd python/app_matheus
panel serve CRUD-acao_preservacao.ipynb --autoreload --show
```

O navegador abre em `http://localhost:5006/CRUD-acao_preservacao`. Para parar, use `Ctrl + C`.

Os outros CRUDs seguem o mesmo comando, dentro da pasta de cada integrante.

## O que cada CRUD faz

- **Consultar:** lista os registros, com busca por nome.
- **Inserir:** valida os campos obrigatórios antes de enviar ao banco.
- **Atualizar:** clique em uma linha da tabela para carregar o formulário e salvar as alterações.
- **Excluir:** pede confirmação antes de apagar.
- **Home e Gráficos:** a aplicação abre em uma Home com dois botões, um para o CRUD e outro para os gráficos da tabela, que são refeitos a cada vez que a tela é aberta.
- **Erros do banco:** chave duplicada, chave estrangeira, campo obrigatório, `CHECK` e regras dos triggers aparecem como mensagens claras, sem derrubar a aplicação.

## Tecnologias

PostgreSQL · Python · psycopg2 (escritas) · SQLAlchemy e pandas (consultas) · Jupyter Notebook · Panel (interface) · Matplotlib (gráficos)

## Entrega

- Vídeo de apresentação: `https://drive.google.com/drive/folders/1rebbdLJ-Pk-5zYzTJr1iasGzlkfxh8xk?usp=drive_link`
- Relatório: `docs/relatorio.pdf`
