
SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS participacao, acao_preservacao, encaminhamento, historico_situacao,
    denuncia, confirmacao, comentario, evidencia, ocorrencia,
    orgao, localizacao, categoria, usuario CASCADE;

CREATE TABLE usuario (
    id            SERIAL PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    senha         VARCHAR(255) NOT NULL,
    perfil        VARCHAR(20)  NOT NULL DEFAULT 'cidadao'
                  CHECK (perfil IN ('cidadao', 'moderador', 'representante', 'administrador')),
    cidade        VARCHAR(60)  NOT NULL,
    telefone      VARCHAR(15),
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE,
    data_cadastro DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE categoria (
    id        SERIAL PRIMARY KEY,
    nome      VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(200)
);

CREATE TABLE localizacao (
    id               SERIAL PRIMARY KEY,
    rua              VARCHAR(100) NOT NULL,
    numero           VARCHAR(10)  NOT NULL DEFAULT 'S/N',
    bairro           VARCHAR(60)  NOT NULL,
    complemento      VARCHAR(60),
    cidade           VARCHAR(60)  NOT NULL,
    estado           CHAR(2)      NOT NULL,
    cep              CHAR(8)      NOT NULL CHECK (cep ~ '^[0-9]{8}$'),
    ponto_referencia VARCHAR(100),
    latitude         NUMERIC(9,6) CHECK (latitude BETWEEN -90 AND 90),
    longitude        NUMERIC(9,6) CHECK (longitude BETWEEN -180 AND 180),
    UNIQUE (cidade, bairro, rua, numero)
);

CREATE TABLE orgao (
    id             SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    tipo           VARCHAR(40)  NOT NULL,
    cidade_atuacao VARCHAR(60)  NOT NULL,
    email          VARCHAR(100) UNIQUE,
    telefone       VARCHAR(15),
    UNIQUE (nome, cidade_atuacao)
);

CREATE TABLE ocorrencia (
    id             SERIAL PRIMARY KEY,
    titulo         VARCHAR(100) NOT NULL,
    descricao      TEXT         NOT NULL,
    data_fato      DATE         NOT NULL,
    hora_fato      TIME,
    data_registro  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    situacao       VARCHAR(20)  NOT NULL DEFAULT 'Registrada'
                   CHECK (situacao IN ('Registrada', 'Em análise', 'Encaminhada', 'Resolvida', 'Arquivada')),
    removida       BOOLEAN      NOT NULL DEFAULT FALSE,
    id_usuario     INT NOT NULL REFERENCES usuario(id),
    id_categoria   INT NOT NULL REFERENCES categoria(id),
    id_localizacao INT NOT NULL REFERENCES localizacao(id),
    CHECK (data_fato <= data_registro::date)
);

-- entidade fraca: a chave e (id_ocorrencia, id); id de 1 a 5 limita a 5 evidencias por ocorrencia
CREATE TABLE evidencia (
    id_ocorrencia INT NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE,
    id            INT NOT NULL CHECK (id BETWEEN 1 AND 5),
    tipo          VARCHAR(20)  NOT NULL CHECK (tipo IN ('imagem', 'documento')),
    arquivo       VARCHAR(255) NOT NULL,
    legenda       VARCHAR(150),
    data_envio    DATE NOT NULL DEFAULT CURRENT_DATE,
    id_usuario    INT NOT NULL REFERENCES usuario(id),
    PRIMARY KEY (id_ocorrencia, id)
);

CREATE TABLE comentario (
    id            SERIAL PRIMARY KEY,
    texto         VARCHAR(500) NOT NULL,
    data_hora     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_usuario    INT NOT NULL REFERENCES usuario(id),
    id_ocorrencia INT NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE
);

CREATE TABLE confirmacao (
    id_usuario    INT  NOT NULL REFERENCES usuario(id),
    id_ocorrencia INT  NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE,
    data          DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (id_usuario, id_ocorrencia)
);

CREATE TABLE denuncia (
    id            SERIAL PRIMARY KEY,
    motivo        VARCHAR(20) NOT NULL CHECK (motivo IN ('falsa', 'duplicada', 'ofensiva', 'outro')),
    observacao    VARCHAR(300),
    status        VARCHAR(20) NOT NULL DEFAULT 'Pendente'
                  CHECK (status IN ('Pendente', 'Procedente', 'Improcedente')),
    data_denuncia DATE NOT NULL DEFAULT CURRENT_DATE,
    id_usuario    INT NOT NULL REFERENCES usuario(id),
    id_ocorrencia INT NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE,
    UNIQUE (id_usuario, id_ocorrencia)
);

CREATE TABLE historico_situacao (
    id                SERIAL PRIMARY KEY,
    situacao_anterior VARCHAR(20) NOT NULL,
    situacao_nova     VARCHAR(20) NOT NULL,
    justificativa     VARCHAR(300),
    data_hora         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_ocorrencia     INT NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE,
    id_usuario        INT NOT NULL REFERENCES usuario(id),
    CHECK (situacao_anterior <> situacao_nova),
    CHECK (situacao_nova <> 'Arquivada' OR justificativa IS NOT NULL)
);

CREATE TABLE encaminhamento (
    id            SERIAL PRIMARY KEY,
    data_envio    DATE NOT NULL DEFAULT CURRENT_DATE,
    providencia   VARCHAR(300),
    data_retorno  DATE,
    resultado     VARCHAR(300),
    id_ocorrencia INT NOT NULL REFERENCES ocorrencia(id) ON DELETE CASCADE,
    id_orgao      INT NOT NULL REFERENCES orgao(id),
    CHECK (data_retorno IS NULL OR data_retorno >= data_envio)
);

-- so pode haver um encaminhamento em aberto (sem retorno) por ocorrencia e orgao
CREATE UNIQUE INDEX ux_encaminhamento_aberto
    ON encaminhamento (id_ocorrencia, id_orgao) WHERE data_retorno IS NULL;

CREATE TABLE acao_preservacao (
    id                   SERIAL PRIMARY KEY,
    nome                 VARCHAR(100) NOT NULL,
    descricao            VARCHAR(300) NOT NULL,
    tipo                 VARCHAR(30)  NOT NULL,
    data_hora            TIMESTAMP    NOT NULL,
    limite_participantes INT CHECK (limite_participantes > 0),
    situacao             VARCHAR(20)  NOT NULL DEFAULT 'Agendada'
                         CHECK (situacao IN ('Agendada', 'Realizada', 'Cancelada')),
    id_responsavel       INT NOT NULL REFERENCES usuario(id),
    id_localizacao       INT NOT NULL REFERENCES localizacao(id),
    id_ocorrencia        INT REFERENCES ocorrencia(id) ON DELETE SET NULL
);

CREATE TABLE participacao (
    id_usuario     INT  NOT NULL REFERENCES usuario(id),
    id_acao        INT  NOT NULL REFERENCES acao_preservacao(id) ON DELETE CASCADE,
    data_inscricao DATE NOT NULL DEFAULT CURRENT_DATE,
    presente       BOOLEAN,
    PRIMARY KEY (id_usuario, id_acao)
);

-- regras que CHECK e UNIQUE nao cobrem

-- o autor nao pode confirmar a propria ocorrencia
CREATE OR REPLACE FUNCTION fn_confirmacao_propria() RETURNS trigger AS $$
BEGIN
    IF NEW.id_usuario = (SELECT id_usuario FROM ocorrencia WHERE id = NEW.id_ocorrencia) THEN
        RAISE EXCEPTION 'O autor nao pode confirmar a propria ocorrencia';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_confirmacao_propria
    BEFORE INSERT ON confirmacao
    FOR EACH ROW EXECUTE FUNCTION fn_confirmacao_propria();

-- ocorrencia resolvida ou arquivada nao recebe comentario
CREATE OR REPLACE FUNCTION fn_comentario_aberto() RETURNS trigger AS $$
BEGIN
    IF (SELECT situacao FROM ocorrencia WHERE id = NEW.id_ocorrencia) IN ('Resolvida', 'Arquivada') THEN
        RAISE EXCEPTION 'Ocorrencia encerrada nao aceita comentarios';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_comentario_aberto
    BEFORE INSERT ON comentario
    FOR EACH ROW EXECUTE FUNCTION fn_comentario_aberto();

-- inscricao so em acao agendada e dentro do limite de vagas
CREATE OR REPLACE FUNCTION fn_participacao_valida() RETURNS trigger AS $$
DECLARE
    v_situacao VARCHAR;
    v_limite   INT;
BEGIN
    SELECT situacao, limite_participantes INTO v_situacao, v_limite
    FROM acao_preservacao WHERE id = NEW.id_acao;

    IF v_situacao <> 'Agendada' THEN
        RAISE EXCEPTION 'A acao nao esta agendada e nao aceita inscricoes';
    END IF;

    IF v_limite IS NOT NULL
       AND (SELECT COUNT(*) FROM participacao WHERE id_acao = NEW.id_acao) >= v_limite THEN
        RAISE EXCEPTION 'A acao ja atingiu o limite de participantes';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_participacao_valida
    BEFORE INSERT ON participacao
    FOR EACH ROW EXECUTE FUNCTION fn_participacao_valida();

-- acao com participantes so pode ser excluida se estiver cancelada
CREATE OR REPLACE FUNCTION fn_acao_delete() RETURNS trigger AS $$
BEGIN
    IF OLD.situacao <> 'Cancelada'
       AND EXISTS (SELECT 1 FROM participacao WHERE id_acao = OLD.id) THEN
        RAISE EXCEPTION 'Acao com participantes so pode ser excluida depois de cancelada';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_acao_delete
    BEFORE DELETE ON acao_preservacao
    FOR EACH ROW EXECUTE FUNCTION fn_acao_delete();

-- denuncia procedente tira a ocorrencia da consulta publica
CREATE OR REPLACE FUNCTION fn_denuncia_procedente() RETURNS trigger AS $$
BEGIN
    IF NEW.status = 'Procedente' AND OLD.status <> 'Procedente' THEN
        UPDATE ocorrencia SET removida = TRUE WHERE id = NEW.id_ocorrencia;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_denuncia_procedente
    AFTER UPDATE ON denuncia
    FOR EACH ROW EXECUTE FUNCTION fn_denuncia_procedente();
