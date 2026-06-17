/* =====================================================================
   MODELO FÍSICO — GESTÃO DE CLUBE DESPORTIVO
   SQL Server (T-SQL)
   17 tabelas correspondentes à Figura 4 (modelo lógico após normalização)
   ===================================================================== */

-- Cria a base de dados (descomenta se ainda não a criaste pelo SSMS)
-- CREATE DATABASE GestaoClubeDesportivo;
-- GO

USE GestaoClubeDesportivo;
GO

/* =====================================================================
   1. CODIGO_POSTAL — tabela de catálogo (introduzida pela 3FN)
   ===================================================================== */
CREATE TABLE CODIGO_POSTAL (
    codigo_postal CHAR(8) NOT NULL,
    localidade    VARCHAR(60) NOT NULL,
    concelho      VARCHAR(60) NOT NULL,
    distrito      VARCHAR(40) NOT NULL,
    CONSTRAINT PK_CodigoPostal PRIMARY KEY (codigo_postal),
    CONSTRAINT CK_CodigoPostal_Formato
        CHECK (codigo_postal LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9]')
);
GO

/* =====================================================================
   2. EPOCA_DESPORTIVA
   ===================================================================== */
CREATE TABLE EPOCA_DESPORTIVA (
    id_epoca    INT IDENTITY(1,1) NOT NULL,
    designacao  VARCHAR(10) NOT NULL,        -- ex: "2025/2026"
    data_inicio DATE NOT NULL,
    data_fim    DATE NOT NULL,
    ativa       BIT NOT NULL CONSTRAINT DF_Epoca_Ativa DEFAULT 0,
    CONSTRAINT PK_Epoca PRIMARY KEY (id_epoca),
    CONSTRAINT UK_Epoca_Designacao UNIQUE (designacao),
    CONSTRAINT CK_Epoca_Datas CHECK (data_fim > data_inicio)
);
GO

/* =====================================================================
   3. ESCALAO
   ===================================================================== */
CREATE TABLE ESCALAO (
    id_escalao INT IDENTITY(1,1) NOT NULL,
    nome       VARCHAR(20) NOT NULL,         -- ex: "Benjamins"
    idade_min  TINYINT NOT NULL,
    idade_max  TINYINT NOT NULL,
    descricao  VARCHAR(200) NULL,
    CONSTRAINT PK_Escalao PRIMARY KEY (id_escalao),
    CONSTRAINT UK_Escalao_Nome UNIQUE (nome),
    CONSTRAINT CK_Escalao_Idades CHECK (idade_min <= idade_max)
);
GO

/* =====================================================================
   4. ESCALAO_EPOCA (entidade associativa, PK composta)
   ===================================================================== */
CREATE TABLE ESCALAO_EPOCA (
    id_escalao  INT NOT NULL,
    id_epoca    INT NOT NULL,
    observacoes VARCHAR(200) NULL,
    ativo       BIT NOT NULL CONSTRAINT DF_EscalaoEpoca_Ativo DEFAULT 1,
    CONSTRAINT PK_EscalaoEpoca PRIMARY KEY (id_escalao, id_epoca),
    CONSTRAINT FK_EscalaoEpoca_Escalao FOREIGN KEY (id_escalao)
        REFERENCES ESCALAO (id_escalao),
    CONSTRAINT FK_EscalaoEpoca_Epoca FOREIGN KEY (id_epoca)
        REFERENCES EPOCA_DESPORTIVA (id_epoca)
);
GO

/* =====================================================================
   5. ENCARREGADO_EDUCACAO
   ===================================================================== */
CREATE TABLE ENCARREGADO_EDUCACAO (
    id_encarregado  INT IDENTITY(1,1) NOT NULL,
    nome_completo   VARCHAR(100) NOT NULL,
    nif             CHAR(9) NOT NULL,
    cc              VARCHAR(12) NULL,
    telefone        VARCHAR(15) NULL,
    email           VARCHAR(100) NULL,
    morada          VARCHAR(200) NULL,
    codigo_postal   CHAR(8) NULL,
    relacao_jogador VARCHAR(20) NULL,        -- "Pai", "Mãe", "Tutor"
    CONSTRAINT PK_Encarregado PRIMARY KEY (id_encarregado),
    CONSTRAINT UK_Encarregado_NIF UNIQUE (nif),
    CONSTRAINT UK_Encarregado_CC  UNIQUE (cc),
    CONSTRAINT FK_Encarregado_CP FOREIGN KEY (codigo_postal)
        REFERENCES CODIGO_POSTAL (codigo_postal),
    CONSTRAINT CK_Encarregado_NIF CHECK (nif NOT LIKE '%[^0-9]%' AND LEN(nif) = 9),
    CONSTRAINT CK_Encarregado_Relacao
        CHECK (relacao_jogador IN ('Pai','Mãe','Tutor','Outro'))
);
GO

/* =====================================================================
   6. JOGADOR
   ===================================================================== */
CREATE TABLE JOGADOR (
    id_jogador      INT IDENTITY(1,1) NOT NULL,
    nome_completo   VARCHAR(100) NOT NULL,
    data_nascimento DATE NOT NULL,
    nif             CHAR(9) NULL,
    cc              VARCHAR(12) NULL,
    numero_socio    INT NULL,
    genero          CHAR(1) NOT NULL,
    nacionalidade   VARCHAR(30) NOT NULL
                    CONSTRAINT DF_Jogador_Nacionalidade DEFAULT 'Portuguesa',
    morada          VARCHAR(200) NULL,
    codigo_postal   CHAR(8) NULL,
    telefone        VARCHAR(15) NULL,
    email           VARCHAR(100) NULL,
    id_encarregado  INT NULL,
    data_registo    DATETIME NOT NULL
                    CONSTRAINT DF_Jogador_DataRegisto DEFAULT GETDATE(),
    CONSTRAINT PK_Jogador PRIMARY KEY (id_jogador),
    CONSTRAINT UK_Jogador_NIF UNIQUE (nif),
    CONSTRAINT UK_Jogador_CC  UNIQUE (cc),
    CONSTRAINT UK_Jogador_NumSocio UNIQUE (numero_socio),
    CONSTRAINT FK_Jogador_CP FOREIGN KEY (codigo_postal)
        REFERENCES CODIGO_POSTAL (codigo_postal),
    CONSTRAINT FK_Jogador_Encarregado FOREIGN KEY (id_encarregado)
        REFERENCES ENCARREGADO_EDUCACAO (id_encarregado),
    CONSTRAINT CK_Jogador_Genero CHECK (genero IN ('M','F')),
    CONSTRAINT CK_Jogador_DataNasc CHECK (data_nascimento < GETDATE())
);
GO

/* =====================================================================
   7. TREINADOR
   ===================================================================== */
CREATE TABLE TREINADOR (
    id_treinador     INT IDENTITY(1,1) NOT NULL,
    nome_completo    VARCHAR(100) NOT NULL,
    nif              CHAR(9) NOT NULL,
    cc               VARCHAR(12) NULL,
    telefone         VARCHAR(15) NULL,
    email            VARCHAR(100) NULL,
    morada           VARCHAR(200) NULL,
    codigo_postal    CHAR(8) NULL,
    data_admissao    DATE NULL,
    certificado_uefa VARCHAR(10) NULL,       -- ex: "UEFA C", "UEFA B"
    CONSTRAINT PK_Treinador PRIMARY KEY (id_treinador),
    CONSTRAINT UK_Treinador_NIF UNIQUE (nif),
    CONSTRAINT UK_Treinador_CC  UNIQUE (cc),
    CONSTRAINT FK_Treinador_CP FOREIGN KEY (codigo_postal)
        REFERENCES CODIGO_POSTAL (codigo_postal)
);
GO

/* =====================================================================
   8. ELEMENTO_EQUIPA_TECNICA (PK composta — derivada de N:M)
   ===================================================================== */
CREATE TABLE ELEMENTO_EQUIPA_TECNICA (
    id_treinador INT NOT NULL,
    id_escalao   INT NOT NULL,
    id_epoca     INT NOT NULL,
    funcao       VARCHAR(15) NOT NULL,
    data_inicio  DATE NOT NULL,
    data_fim     DATE NULL,
    CONSTRAINT PK_EquipaTecnica PRIMARY KEY (id_treinador, id_escalao, id_epoca),
    CONSTRAINT FK_EquipaTec_Treinador FOREIGN KEY (id_treinador)
        REFERENCES TREINADOR (id_treinador),
    CONSTRAINT FK_EquipaTec_EscalaoEpoca FOREIGN KEY (id_escalao, id_epoca)
        REFERENCES ESCALAO_EPOCA (id_escalao, id_epoca),
    CONSTRAINT CK_EquipaTec_Funcao
        CHECK (funcao IN ('Principal','Adjunto','GuardaRedes')),
    CONSTRAINT CK_EquipaTec_Datas
        CHECK (data_fim IS NULL OR data_fim >= data_inicio)
);
GO

/* =====================================================================
   9. INSCRICAO (associativa: jogador × escalao_epoca)
   ===================================================================== */
CREATE TABLE INSCRICAO (
    id_inscricao    INT IDENTITY(1,1) NOT NULL,
    id_jogador      INT NOT NULL,
    id_escalao      INT NOT NULL,
    id_epoca        INT NOT NULL,
    estado          VARCHAR(15) NOT NULL
                    CONSTRAINT DF_Inscricao_Estado DEFAULT 'Pendente',
    data_submissao  DATETIME NOT NULL
                    CONSTRAINT DF_Inscricao_DataSub DEFAULT GETDATE(),
    data_validacao  DATETIME NULL,
    CONSTRAINT PK_Inscricao PRIMARY KEY (id_inscricao),
    CONSTRAINT FK_Inscricao_Jogador FOREIGN KEY (id_jogador)
        REFERENCES JOGADOR (id_jogador),
    CONSTRAINT FK_Inscricao_EscalaoEpoca FOREIGN KEY (id_escalao, id_epoca)
        REFERENCES ESCALAO_EPOCA (id_escalao, id_epoca),
    CONSTRAINT UK_Inscricao_Jog_EscEpoca UNIQUE (id_jogador, id_escalao, id_epoca),
    CONSTRAINT CK_Inscricao_Estado
        CHECK (estado IN ('Pendente','Ativa','Suspensa','Cancelada','Rejeitada'))
);
GO

/* =====================================================================
   10. INSCRICAO_FEDERATIVA
   ===================================================================== */
CREATE TABLE INSCRICAO_FEDERATIVA (
    id_insc_fed     INT IDENTITY(1,1) NOT NULL,
    id_inscricao    INT NOT NULL,
    numero_federado VARCHAR(20) NOT NULL,
    data_submissao  DATE NOT NULL,
    data_aprovacao  DATE NULL,
    data_fim        DATE NULL,
    estado          VARCHAR(15) NOT NULL
                    CONSTRAINT DF_InscFed_Estado DEFAULT 'EmProcesso',
    CONSTRAINT PK_InscricaoFed PRIMARY KEY (id_insc_fed),
    CONSTRAINT UK_InscFed_Inscricao UNIQUE (id_inscricao),
    CONSTRAINT UK_InscFed_Numero UNIQUE (numero_federado),
    CONSTRAINT FK_InscFed_Inscricao FOREIGN KEY (id_inscricao)
        REFERENCES INSCRICAO (id_inscricao),
    CONSTRAINT CK_InscFed_Estado
        CHECK (estado IN ('EmProcesso','Aprovada','Recusada','Expirada','PorRenovar'))
);
GO

/* =====================================================================
   11. TREINO
   ===================================================================== */
CREATE TABLE TREINO (
    id_treino        INT IDENTITY(1,1) NOT NULL,
    id_escalao       INT NOT NULL,
    id_epoca         INT NOT NULL,
    data             DATE NOT NULL,
    hora_inicio      TIME NOT NULL,
    duracao_minutos  SMALLINT NOT NULL
                     CONSTRAINT DF_Treino_Duracao DEFAULT 90,
    local            VARCHAR(80) NULL,
    estado           VARCHAR(15) NOT NULL
                     CONSTRAINT DF_Treino_Estado DEFAULT 'Planeado',
    observacoes      VARCHAR(255) NULL,
    CONSTRAINT PK_Treino PRIMARY KEY (id_treino),
    CONSTRAINT FK_Treino_EscalaoEpoca FOREIGN KEY (id_escalao, id_epoca)
        REFERENCES ESCALAO_EPOCA (id_escalao, id_epoca),
    CONSTRAINT CK_Treino_Estado
        CHECK (estado IN ('Planeado','Realizado','Cancelado')),
    CONSTRAINT CK_Treino_Duracao CHECK (duracao_minutos BETWEEN 15 AND 300)
);
GO

/* =====================================================================
   12. PRESENCA (PK composta — derivada de N:M)
   ===================================================================== */
CREATE TABLE PRESENCA (
    id_inscricao INT NOT NULL,
    id_treino    INT NOT NULL,
    estado       VARCHAR(15) NOT NULL,
    CONSTRAINT PK_Presenca PRIMARY KEY (id_inscricao, id_treino),
    CONSTRAINT FK_Presenca_Inscricao FOREIGN KEY (id_inscricao)
        REFERENCES INSCRICAO (id_inscricao),
    CONSTRAINT FK_Presenca_Treino FOREIGN KEY (id_treino)
        REFERENCES TREINO (id_treino),
    CONSTRAINT CK_Presenca_Estado
        CHECK (estado IN ('Presente','Ausente','Justificada','Atraso'))
);
GO

/* =====================================================================
   13. QUOTA
   ===================================================================== */
CREATE TABLE QUOTA (
    id_quota         INT IDENTITY(1,1) NOT NULL,
    id_inscricao     INT NOT NULL,
    tipo             VARCHAR(10) NOT NULL,
    valor            DECIMAL(8,2) NOT NULL,
    mes_referencia   TINYINT NULL,
    ano_referencia   SMALLINT NOT NULL,
    data_vencimento  DATE NOT NULL,
    data_pagamento   DATE NULL,
    estado           VARCHAR(10) NOT NULL
                     CONSTRAINT DF_Quota_Estado DEFAULT 'Pendente',
    CONSTRAINT PK_Quota PRIMARY KEY (id_quota),
    CONSTRAINT FK_Quota_Inscricao FOREIGN KEY (id_inscricao)
        REFERENCES INSCRICAO (id_inscricao),
    CONSTRAINT CK_Quota_Tipo CHECK (tipo IN ('Inscricao','Mensal')),
    CONSTRAINT CK_Quota_Estado
        CHECK (estado IN ('Pendente','Paga','EmAtraso','Anulada')),
    CONSTRAINT CK_Quota_Mes CHECK (mes_referencia IS NULL OR mes_referencia BETWEEN 1 AND 12),
    CONSTRAINT CK_Quota_Valor CHECK (valor >= 0)
);
GO

/* =====================================================================
   14. PAGAMENTO  (1:1 com QUOTA — uma quota é liquidada por no máximo um pagamento)
   ===================================================================== */
CREATE TABLE PAGAMENTO (
    id_pagamento INT IDENTITY(1,1) NOT NULL,
    id_quota     INT NOT NULL,
    data         DATETIME NOT NULL CONSTRAINT DF_Pagamento_Data DEFAULT GETDATE(),
    valor        DECIMAL(8,2) NOT NULL,
    metodo       VARCHAR(15) NOT NULL,
    referencia   VARCHAR(50) NULL,
    CONSTRAINT PK_Pagamento PRIMARY KEY (id_pagamento),
    CONSTRAINT UK_Pagamento_Quota UNIQUE (id_quota),    -- garante 1:1
    CONSTRAINT FK_Pagamento_Quota FOREIGN KEY (id_quota)
        REFERENCES QUOTA (id_quota),
    CONSTRAINT CK_Pagamento_Metodo
        CHECK (metodo IN ('Multibanco','Transferencia','Dinheiro','MBWay')),
    CONSTRAINT CK_Pagamento_Valor CHECK (valor > 0)
);
GO

/* =====================================================================
   15. ALERTA  (super-tipo da hierarquia ISA)
   ===================================================================== */
CREATE TABLE ALERTA (
    id_alerta       INT IDENTITY(1,1) NOT NULL,
    tipo            VARCHAR(20) NOT NULL,    -- "Federativa" / "Assiduidade"
    data_geracao    DATETIME NOT NULL
                    CONSTRAINT DF_Alerta_DataGer DEFAULT GETDATE(),
    resolvido       BIT NOT NULL
                    CONSTRAINT DF_Alerta_Resolvido DEFAULT 0,
    data_resolucao  DATETIME NULL,
    CONSTRAINT PK_Alerta PRIMARY KEY (id_alerta),
    CONSTRAINT CK_Alerta_Tipo CHECK (tipo IN ('Federativa','Assiduidade'))
);
GO

/* =====================================================================
   16. ALERTA_FEDERATIVA (sub-tipo: PK = FK para ALERTA)
   ===================================================================== */
CREATE TABLE ALERTA_FEDERATIVA (
    id_alerta   INT NOT NULL,
    id_insc_fed INT NOT NULL,
    subtipo     VARCHAR(15) NOT NULL,
    CONSTRAINT PK_AlertaFed PRIMARY KEY (id_alerta),
    CONSTRAINT FK_AlertaFed_Alerta FOREIGN KEY (id_alerta)
        REFERENCES ALERTA (id_alerta),
    CONSTRAINT FK_AlertaFed_InscFed FOREIGN KEY (id_insc_fed)
        REFERENCES INSCRICAO_FEDERATIVA (id_insc_fed),
    CONSTRAINT CK_AlertaFed_Subtipo CHECK (subtipo IN ('PorRenovar','Expirada'))
);
GO

/* =====================================================================
   17. ALERTA_ASSIDUIDADE (sub-tipo: PK = FK para ALERTA)
   ===================================================================== */
CREATE TABLE ALERTA_ASSIDUIDADE (
    id_alerta        INT NOT NULL,
    id_inscricao     INT NOT NULL,
    taxa_no_momento  DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_AlertaAss PRIMARY KEY (id_alerta),
    CONSTRAINT FK_AlertaAss_Alerta FOREIGN KEY (id_alerta)
        REFERENCES ALERTA (id_alerta),
    CONSTRAINT FK_AlertaAss_Inscricao FOREIGN KEY (id_inscricao)
        REFERENCES INSCRICAO (id_inscricao),
    CONSTRAINT CK_AlertaAss_Taxa
        CHECK (taxa_no_momento BETWEEN 0 AND 100)
);
GO

/* =====================================================================
   ÍNDICES NÃO-CLUSTERED ADICIONAIS (sobre FKs e colunas de pesquisa)
   ===================================================================== */
CREATE INDEX IX_Jogador_Encarregado    ON JOGADOR (id_encarregado);
CREATE INDEX IX_Inscricao_Jogador      ON INSCRICAO (id_jogador);
CREATE INDEX IX_Inscricao_EscalaoEpoca ON INSCRICAO (id_escalao, id_epoca);
CREATE INDEX IX_Treino_EscalaoEpoca    ON TREINO (id_escalao, id_epoca);
CREATE INDEX IX_Treino_Data            ON TREINO (data);
CREATE INDEX IX_Quota_Inscricao        ON QUOTA (id_inscricao);
CREATE INDEX IX_Quota_Estado           ON QUOTA (estado);
CREATE INDEX IX_AlertaAss_Inscricao    ON ALERTA_ASSIDUIDADE (id_inscricao);
CREATE INDEX IX_AlertaFed_InscFed      ON ALERTA_FEDERATIVA (id_insc_fed);
GO

PRINT 'Modelo físico criado com sucesso — 17 tabelas e índices.';
GO