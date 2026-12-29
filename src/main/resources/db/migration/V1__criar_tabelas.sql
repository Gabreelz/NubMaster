CREATE TABLE usuario (
    id          UUID         PRIMARY KEY,
    nome        VARCHAR(150) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    senha_hash  VARCHAR(255) NOT NULL,
    perfil      VARCHAR(30)  NOT NULL,
    criado_em   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE cliente (
    id               UUID        PRIMARY KEY,
    usuario_id       UUID        NOT NULL UNIQUE REFERENCES usuario (id),
    cpf              VARCHAR(11) NOT NULL UNIQUE,
    data_nascimento  DATE,
    telefone         VARCHAR(20)
);

CREATE TABLE conta (
    id          UUID          PRIMARY KEY,
    numero      VARCHAR(20)   NOT NULL UNIQUE,
    agencia     VARCHAR(10)   NOT NULL,
    tipo        VARCHAR(30)   NOT NULL,
    saldo       NUMERIC(19,2) NOT NULL DEFAULT 0,
    limite      NUMERIC(19,2) NOT NULL DEFAULT 0,
    status      VARCHAR(30)   NOT NULL,
    cliente_id  UUID          NOT NULL REFERENCES cliente (id),
    versao      BIGINT        NOT NULL DEFAULT 0,
    criado_em   TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_conta_saldo CHECK (saldo >= -limite)
);

CREATE TABLE transacao (
    id                    UUID          PRIMARY KEY,
    tipo                  VARCHAR(30)   NOT NULL,
    valor                 NUMERIC(19,2) NOT NULL,
    saldo_apos            NUMERIC(19,2) NOT NULL,
    conta_id              UUID          NOT NULL REFERENCES conta (id),
    conta_relacionada_id  UUID          REFERENCES conta (id),
    descricao             VARCHAR(255),
    chave_idempotencia    VARCHAR(100),
    criado_em             TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT ck_transacao_valor CHECK (valor > 0)
);

CREATE INDEX idx_conta_cliente ON conta (cliente_id);
CREATE INDEX idx_transacao_conta_data ON transacao (conta_id, criado_em);
CREATE INDEX idx_transacao_idempotencia ON transacao (chave_idempotencia);

