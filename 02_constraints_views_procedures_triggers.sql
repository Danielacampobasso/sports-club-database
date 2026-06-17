/* =====================================================================
   MODELO FÍSICO — GESTÃO DE CLUBE DESPORTIVO (v3, idempotente)
   ---------------------------------------------------------------------
   Pode ser executado quantas vezes for necessário sem dar erros.
   Em cada bloco:
     • ALTER TABLE       → tem IF NOT EXISTS / IF EXISTS
     • CREATE INDEX      → tem IF NOT EXISTS
     • INSERTs (4.2)     → tem IF NOT EXISTS (SELECT 1 FROM TABELA)
     • CREATE OR ALTER   → substitui se existir
   ===================================================================== */

USE GestaoClubeDesportivo;
GO


/* =====================================================================
   ALTERAÇÕES DE ESTRUTURA (CHECKs e índice filtrado)
   ===================================================================== */

-- CK_Jogador_NIF
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Jogador_NIF')
    ALTER TABLE JOGADOR
    ADD CONSTRAINT CK_Jogador_NIF
        CHECK (nif IS NULL OR (nif NOT LIKE '%[^0-9]%' AND LEN(nif) = 9));
GO

-- CK_Treinador_NIF
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Treinador_NIF')
    ALTER TABLE TREINADOR
    ADD CONSTRAINT CK_Treinador_NIF
        CHECK (nif NOT LIKE '%[^0-9]%' AND LEN(nif) = 9);
GO

-- CK_Presenca_Estado (estender com 'Pendente')
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'CK_Presenca_Estado')
    ALTER TABLE PRESENCA DROP CONSTRAINT CK_Presenca_Estado;
GO
ALTER TABLE PRESENCA
ADD CONSTRAINT CK_Presenca_Estado
    CHECK (estado IN ('Pendente','Presente','Ausente','Justificada','Atraso'));
GO

-- UX_Inscricao_Jogador_Epoca_Ativa (índice único filtrado)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Inscricao_Jogador_Epoca_Ativa')
    CREATE UNIQUE INDEX UX_Inscricao_Jogador_Epoca_Ativa
        ON INSCRICAO (id_jogador, id_epoca)
        WHERE estado = 'Ativa';
GO


/* =====================================================================
   4.2  DADOS DE TESTE
   Cada bloco só insere se a tabela estiver vazia.
   ===================================================================== */

-- 1) CODIGO_POSTAL
IF NOT EXISTS (SELECT 1 FROM CODIGO_POSTAL)
INSERT INTO CODIGO_POSTAL (codigo_postal, localidade, concelho, distrito) VALUES
('4400-001', 'Vila Nova de Gaia', 'Vila Nova de Gaia', 'Porto'),
('4000-001', 'Porto',             'Porto',             'Porto'),
('4470-001', 'Maia',              'Maia',              'Porto'),
('4435-001', 'Rio Tinto',         'Gondomar',          'Porto'),
('4480-001', 'Vila do Conde',     'Vila do Conde',     'Porto'),
('4200-001', 'Paranhos',          'Porto',             'Porto');
GO

-- 2) EPOCA_DESPORTIVA
IF NOT EXISTS (SELECT 1 FROM EPOCA_DESPORTIVA)
BEGIN
    SET IDENTITY_INSERT EPOCA_DESPORTIVA ON;
    INSERT INTO EPOCA_DESPORTIVA (id_epoca, designacao, data_inicio, data_fim, ativa) VALUES
    (1, '2024/2025', '2024-08-01', '2025-07-31', 0),
    (2, '2025/2026', '2025-08-01', '2026-07-31', 1);
    SET IDENTITY_INSERT EPOCA_DESPORTIVA OFF;
END
GO

-- 3) ESCALAO
IF NOT EXISTS (SELECT 1 FROM ESCALAO)
BEGIN
    SET IDENTITY_INSERT ESCALAO ON;
    INSERT INTO ESCALAO (id_escalao, nome, idade_min, idade_max, descricao) VALUES
    (1, 'Petizes',   5, 6,  'Iniciação ao futebol'),
    (2, 'Traquinas', 7, 8,  'Formação base'),
    (3, 'Benjamins', 9, 10, 'Desenvolvimento técnico'),
    (4, 'Infantis', 11, 12, 'Competição regional');
    SET IDENTITY_INSERT ESCALAO OFF;
END
GO

-- 4) ESCALAO_EPOCA
IF NOT EXISTS (SELECT 1 FROM ESCALAO_EPOCA)
INSERT INTO ESCALAO_EPOCA (id_escalao, id_epoca, observacoes, ativo) VALUES
(1, 1, NULL, 1), (2, 1, NULL, 1), (3, 1, NULL, 1), (4, 1, NULL, 1),
(1, 2, NULL, 1), (2, 2, NULL, 1), (3, 2, NULL, 1), (4, 2, NULL, 1);
GO

-- 5) ENCARREGADO_EDUCACAO
IF NOT EXISTS (SELECT 1 FROM ENCARREGADO_EDUCACAO)
BEGIN
    SET IDENTITY_INSERT ENCARREGADO_EDUCACAO ON;
    INSERT INTO ENCARREGADO_EDUCACAO
        (id_encarregado, nome_completo, nif, cc, telefone, email, morada, codigo_postal, relacao_jogador) VALUES
    (1, 'Maria Silva',    '234567891', '12345678', '912345678', 'maria.silva@email.pt',    'Rua das Flores, 12',   '4400-001', 'Mãe'),
    (2, 'João Pereira',   '234567892', '12345679', '913456789', 'joao.pereira@email.pt',   'Av. da República, 45', '4000-001', 'Pai'),
    (3, 'Ana Costa',      '234567893', '12345680', '914567890', 'ana.costa@email.pt',      'Rua Nova, 78',          '4470-001', 'Mãe'),
    (4, 'Carlos Santos',  '234567894', '12345681', '915678901', 'carlos.santos@email.pt',  'Travessa do Sol, 23',   '4435-001', 'Pai'),
    (5, 'Sofia Marques',  '234567895', '12345682', '916789012', 'sofia.marques@email.pt',  'Rua do Mar, 56',        '4480-001', 'Mãe'),
    (6, 'Pedro Oliveira', '234567896', '12345683', '917890123', 'pedro.oliveira@email.pt', 'Rua Central, 9',        '4200-001', 'Tutor');
    SET IDENTITY_INSERT ENCARREGADO_EDUCACAO OFF;
END
GO

-- 6) JOGADOR
IF NOT EXISTS (SELECT 1 FROM JOGADOR)
BEGIN
    SET IDENTITY_INSERT JOGADOR ON;
    INSERT INTO JOGADOR
        (id_jogador, nome_completo, data_nascimento, nif, cc, numero_socio, genero,
         nacionalidade, morada, codigo_postal, telefone, email, id_encarregado, data_registo) VALUES
    (1, 'João Silva',      '2016-03-12', '273645781', '22345678', 1001, 'M', 'Portuguesa', 'Rua das Flores, 12',   '4400-001', NULL, NULL, 1, '2024-08-10'),
    (2, 'Tiago Pereira',   '2015-06-22', '273645782', '22345679', 1002, 'M', 'Portuguesa', 'Av. da República, 45', '4000-001', NULL, NULL, 2, '2024-08-12'),
    (3, 'Beatriz Costa',   '2017-01-30', '273645783', '22345680', 1003, 'F', 'Portuguesa', 'Rua Nova, 78',         '4470-001', NULL, NULL, 3, '2024-08-15'),
    (4, 'Rodrigo Santos',  '2014-11-05', '273645784', '22345681', 1004, 'M', 'Portuguesa', 'Travessa do Sol, 23',  '4435-001', NULL, NULL, 4, '2024-08-18'),
    (5, 'Mariana Marques', '2018-04-17', '273645785', '22345682', 1005, 'F', 'Portuguesa', 'Rua do Mar, 56',       '4480-001', NULL, NULL, 5, '2024-09-01'),
    (6, 'Diogo Oliveira',  '2013-09-09', '273645786', '22345683', 1006, 'M', 'Portuguesa', 'Rua Central, 9',       '4200-001', NULL, NULL, 6, '2024-09-05'),
    (7, 'Francisco Silva', '2016-07-14', '273645787', '22345684', 1007, 'M', 'Portuguesa', 'Rua das Flores, 12',   '4400-001', NULL, NULL, 1, '2025-08-15'),
    (8, 'Inês Costa',      '2015-12-28', '273645788', '22345685', 1008, 'F', 'Portuguesa', 'Rua Nova, 78',         '4470-001', NULL, NULL, 3, '2025-08-20');
    SET IDENTITY_INSERT JOGADOR OFF;
END
GO

-- 7) TREINADOR
IF NOT EXISTS (SELECT 1 FROM TREINADOR)
BEGIN
    SET IDENTITY_INSERT TREINADOR ON;
    INSERT INTO TREINADOR
        (id_treinador, nome_completo, nif, cc, telefone, email, morada, codigo_postal, data_admissao, certificado_uefa) VALUES
    (1, 'Rui Almeida',     '210123451', '33345678', '961234567', 'rui.almeida@clube.pt',     'Av. Principal, 100',   '4000-001', '2022-09-01', 'UEFA C'),
    (2, 'Miguel Carvalho', '210123452', '33345679', '962345678', 'miguel.carvalho@clube.pt', 'Rua do Centro, 50',    '4400-001', '2023-08-15', 'UEFA B'),
    (3, 'Luís Ferreira',   '210123453', '33345680', '963456789', 'luis.ferreira@clube.pt',   'Rua dos Pinheiros, 8', '4470-001', '2024-07-01', 'UEFA C');
    SET IDENTITY_INSERT TREINADOR OFF;
END
GO

-- 8) ELEMENTO_EQUIPA_TECNICA
IF NOT EXISTS (SELECT 1 FROM ELEMENTO_EQUIPA_TECNICA)
INSERT INTO ELEMENTO_EQUIPA_TECNICA (id_treinador, id_escalao, id_epoca, funcao, data_inicio, data_fim) VALUES
(1, 3, 1, 'Principal', '2024-08-01', '2025-07-31'),
(1, 3, 2, 'Principal', '2025-08-01', NULL),
(2, 4, 1, 'Principal', '2024-08-01', '2025-07-31'),
(2, 4, 2, 'Principal', '2025-08-01', NULL),
(3, 2, 2, 'Adjunto',   '2025-08-01', NULL);
GO

-- 9) INSCRICAO
IF NOT EXISTS (SELECT 1 FROM INSCRICAO)
BEGIN
    SET IDENTITY_INSERT INSCRICAO ON;
    INSERT INTO INSCRICAO
        (id_inscricao, id_jogador, id_escalao, id_epoca, estado, data_submissao, data_validacao) VALUES
    (1, 1, 3, 1, 'Ativa', '2024-08-10', '2024-08-12'),
    (2, 2, 3, 1, 'Ativa', '2024-08-12', '2024-08-14'),
    (3, 4, 4, 1, 'Ativa', '2024-08-18', '2024-08-20'),
    (4, 6, 4, 1, 'Ativa', '2024-09-05', '2024-09-06'),
    (5, 1, 3, 2, 'Ativa',    '2025-08-15', '2025-08-17'),
    (6, 2, 3, 2, 'Ativa',    '2025-08-15', '2025-08-17'),
    (7, 4, 4, 2, 'Ativa',    '2025-08-16', '2025-08-18'),
    (8, 6, 4, 2, 'Ativa',    '2025-08-16', '2025-08-18'),
    (9, 7, 3, 2, 'Pendente', '2025-08-20', NULL),
    (10,8, 3, 2, 'Ativa',    '2025-08-22', '2025-08-25');
    SET IDENTITY_INSERT INSCRICAO OFF;
END
GO

-- 10) INSCRICAO_FEDERATIVA
IF NOT EXISTS (SELECT 1 FROM INSCRICAO_FEDERATIVA)
BEGIN
    SET IDENTITY_INSERT INSCRICAO_FEDERATIVA ON;
    INSERT INTO INSCRICAO_FEDERATIVA
        (id_insc_fed, id_inscricao, numero_federado, data_submissao, data_aprovacao, data_fim, estado) VALUES
    (1, 1, 'FED-2024-0001', '2024-08-15', '2024-08-25', '2025-07-31', 'Expirada'),
    (2, 2, 'FED-2024-0002', '2024-08-15', '2024-08-25', '2025-07-31', 'Expirada'),
    (3, 5, 'FED-2025-0001', '2025-08-20', '2025-08-30', '2026-07-31', 'Aprovada'),
    (4, 6, 'FED-2025-0002', '2025-08-20', '2025-08-30', '2026-07-31', 'Aprovada'),
    (5, 7, 'FED-2025-0003', '2025-08-21', '2025-09-01', '2026-06-15', 'Aprovada'),
    (6, 8, 'FED-2025-0004', '2025-08-21', '2025-09-01', '2026-07-31', 'Aprovada');
    SET IDENTITY_INSERT INSCRICAO_FEDERATIVA OFF;
END
GO

-- 11) TREINO
IF NOT EXISTS (SELECT 1 FROM TREINO)
BEGIN
    SET IDENTITY_INSERT TREINO ON;
    INSERT INTO TREINO
        (id_treino, id_escalao, id_epoca, data, hora_inicio, duracao_minutos, local, estado, observacoes) VALUES
    (1, 3, 2, '2025-09-05', '18:30', 90, 'Campo Principal',  'Realizado', NULL),
    (2, 3, 2, '2025-09-08', '18:30', 90, 'Campo Principal',  'Realizado', NULL),
    (3, 3, 2, '2025-09-12', '18:30', 90, 'Campo Principal',  'Realizado', NULL),
    (4, 3, 2, '2025-09-15', '18:30', 90, 'Campo Principal',  'Realizado', NULL),
    (5, 4, 2, '2025-09-06', '19:00', 90, 'Campo Secundário', 'Realizado', NULL),
    (6, 4, 2, '2025-09-09', '19:00', 90, 'Campo Secundário', 'Realizado', NULL),
    (7, 3, 2, '2026-05-25', '18:30', 90, 'Campo Principal',  'Planeado',  NULL),
    (8, 3, 2, '2026-05-28', '18:30', 90, 'Campo Principal',  'Planeado',  NULL),
    (9, 4, 2, '2026-05-26', '19:00', 90, 'Campo Secundário', 'Planeado',  NULL),
    (10,4, 2, '2026-05-29', '19:00', 90, 'Campo Secundário', 'Planeado',  NULL);
    SET IDENTITY_INSERT TREINO OFF;
END
GO

-- 12) PRESENCA
IF NOT EXISTS (SELECT 1 FROM PRESENCA)
INSERT INTO PRESENCA (id_inscricao, id_treino, estado) VALUES
(5, 1, 'Presente'), (6, 1, 'Presente'),  (10, 1, 'Ausente'),
(5, 2, 'Presente'), (6, 2, 'Justificada'),(10, 2, 'Presente'),
(5, 3, 'Presente'), (6, 3, 'Presente'),  (10, 3, 'Atraso'),
(5, 4, 'Ausente'),  (6, 4, 'Presente'),  (10, 4, 'Presente'),
(7, 5, 'Presente'), (8, 5, 'Presente'),
(7, 6, 'Presente'), (8, 6, 'Justificada');
GO

-- 13) QUOTA
IF NOT EXISTS (SELECT 1 FROM QUOTA)
BEGIN
    SET IDENTITY_INSERT QUOTA ON;
    INSERT INTO QUOTA
        (id_quota, id_inscricao, tipo, valor, mes_referencia, ano_referencia,
         data_vencimento, data_pagamento, estado) VALUES
    (1, 5, 'Inscricao', 80.00, NULL, 2025, '2025-09-08', '2025-09-05', 'Paga'),
    (2, 6, 'Inscricao', 80.00, NULL, 2025, '2025-09-08', '2025-09-07', 'Paga'),
    (3, 7, 'Inscricao', 80.00, NULL, 2025, '2025-09-08', '2025-09-06', 'Paga'),
    (4, 8, 'Inscricao', 80.00, NULL, 2025, '2025-09-08', '2025-09-08', 'Paga'),
    (5, 10,'Inscricao', 80.00, NULL, 2025, '2025-09-08', NULL,         'EmAtraso'),
    (6, 5, 'Mensal', 25.00, 9,  2025, '2025-09-08', '2025-09-05', 'Paga'),
    (7, 5, 'Mensal', 25.00, 10, 2025, '2025-10-08', '2025-10-03', 'Paga'),
    (8, 5, 'Mensal', 25.00, 11, 2025, '2025-11-08', NULL,         'EmAtraso'),
    (9, 6, 'Mensal', 25.00, 9,  2025, '2025-09-08', '2025-09-07', 'Paga'),
    (10,6, 'Mensal', 25.00, 10, 2025, '2025-10-08', '2025-10-10', 'Paga'),
    (11,7, 'Mensal', 25.00, 9,  2025, '2025-09-08', '2025-09-06', 'Paga'),
    (12,8, 'Mensal', 25.00, 9,  2025, '2025-09-08', '2025-09-08', 'Paga'),
    (13,10,'Mensal', 25.00, 9,  2025, '2025-09-08', NULL,         'EmAtraso');
    SET IDENTITY_INSERT QUOTA OFF;
END
GO

-- 14) PAGAMENTO
IF NOT EXISTS (SELECT 1 FROM PAGAMENTO)
BEGIN
    SET IDENTITY_INSERT PAGAMENTO ON;
    INSERT INTO PAGAMENTO
        (id_pagamento, id_quota, data, valor, metodo, referencia) VALUES
    (1, 1, '2025-09-05 14:32', 80.00, 'MBWay',         '912345678'),
    (2, 2, '2025-09-07 10:15', 80.00, 'Multibanco',    '23456789012345'),
    (3, 3, '2025-09-06 16:48', 80.00, 'Transferencia', 'PT5000111122223333'),
    (4, 4, '2025-09-08 09:20', 80.00, 'MBWay',         '916789012'),
    (5, 6, '2025-09-05 14:32', 25.00, 'MBWay',         '912345678'),
    (6, 7, '2025-10-03 11:00', 25.00, 'Multibanco',    '23456789022345'),
    (7, 9, '2025-09-07 10:15', 25.00, 'Multibanco',    '23456789012346'),
    (8, 10,'2025-10-10 12:30', 25.00, 'Transferencia', 'PT5000111122224444'),
    (9, 11,'2025-09-06 16:48', 25.00, 'Transferencia', 'PT5000111122225555'),
    (10,12,'2025-09-08 09:20', 25.00, 'MBWay',         '916789013');
    SET IDENTITY_INSERT PAGAMENTO OFF;
END
GO

-- 15) ALERTA + sub-tipos
IF NOT EXISTS (SELECT 1 FROM ALERTA)
BEGIN
    SET IDENTITY_INSERT ALERTA ON;
    INSERT INTO ALERTA (id_alerta, tipo, data_geracao, resolvido, data_resolucao) VALUES
    (1, 'Assiduidade', '2025-09-16 08:00', 0, NULL),
    (2, 'Federativa',  '2026-05-15 09:00', 0, NULL),
    (3, 'Assiduidade', '2025-11-10 08:00', 1, '2025-11-12 14:30');
    SET IDENTITY_INSERT ALERTA OFF;
END
GO

IF NOT EXISTS (SELECT 1 FROM ALERTA_ASSIDUIDADE)
INSERT INTO ALERTA_ASSIDUIDADE (id_alerta, id_inscricao, taxa_no_momento) VALUES
(1, 10, 50.00),
(3, 5,  65.00);
GO

IF NOT EXISTS (SELECT 1 FROM ALERTA_FEDERATIVA)
INSERT INTO ALERTA_FEDERATIVA (id_alerta, id_insc_fed, subtipo) VALUES
(2, 5, 'PorRenovar');
GO


/* =====================================================================
   4.3  CONSULTAS PROPOSTAS
   ===================================================================== */

-- 4.3.1  Jogadores ativos por escalão na época em curso
SELECT
    e.nome              AS escalao,
    ep.designacao       AS epoca,
    j.numero_socio,
    j.nome_completo     AS jogador,
    DATEDIFF(YEAR, j.data_nascimento, GETDATE()) AS idade
FROM INSCRICAO i
JOIN JOGADOR  j  ON j.id_jogador = i.id_jogador
JOIN ESCALAO  e  ON e.id_escalao = i.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca
WHERE ep.ativa = 1
  AND i.estado = 'Ativa'
ORDER BY e.nome, j.nome_completo;
GO

-- 4.3.2  Taxa de assiduidade por jogador na época em curso
SELECT
    j.nome_completo                                                         AS jogador,
    e.nome                                                                  AS escalao,
    COUNT(p.id_treino)                                                      AS treinos_marcados,
    SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)      AS presencas,
    CAST(100.0 * SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
         / NULLIF(COUNT(p.id_treino),0) AS DECIMAL(5,2))                    AS taxa_pct
FROM INSCRICAO i
JOIN JOGADOR j  ON j.id_jogador = i.id_jogador
JOIN ESCALAO e  ON e.id_escalao = i.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca
LEFT JOIN PRESENCA p ON p.id_inscricao = i.id_inscricao
WHERE ep.ativa = 1 AND i.estado = 'Ativa'
GROUP BY j.nome_completo, e.nome
ORDER BY taxa_pct ASC;
GO

-- 4.3.3  Quotas em atraso
SELECT
    j.nome_completo            AS jogador,
    q.tipo,
    q.mes_referencia,
    q.ano_referencia,
    q.valor,
    q.data_vencimento,
    DATEDIFF(DAY, q.data_vencimento, GETDATE()) AS dias_atraso
FROM QUOTA q
JOIN INSCRICAO i ON i.id_inscricao = q.id_inscricao
JOIN JOGADOR   j ON j.id_jogador   = i.id_jogador
WHERE q.estado IN ('Pendente','EmAtraso')
  AND q.data_vencimento < CAST(GETDATE() AS DATE)
ORDER BY dias_atraso DESC;
GO

-- 4.3.4  Próximos treinos
SELECT
    t.data,
    t.hora_inicio,
    e.nome AS escalao,
    t.local,
    t.duracao_minutos
FROM TREINO t
JOIN ESCALAO e ON e.id_escalao = t.id_escalao
WHERE t.estado = 'Planeado'
  AND t.data BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 14, GETDATE())
ORDER BY t.data, t.hora_inicio;
GO

-- 4.3.5  Treinadores e respetivos escalões
SELECT
    tr.nome_completo  AS treinador,
    tr.certificado_uefa,
    e.nome            AS escalao,
    eet.funcao,
    eet.data_inicio
FROM ELEMENTO_EQUIPA_TECNICA eet
JOIN TREINADOR tr ON tr.id_treinador = eet.id_treinador
JOIN ESCALAO   e  ON e.id_escalao   = eet.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = eet.id_epoca
WHERE ep.ativa = 1
ORDER BY e.nome, eet.funcao;
GO

-- 4.3.6  Inscrições federativas a expirar
SELECT
    j.nome_completo AS jogador,
    ifd.numero_federado,
    ifd.data_fim,
    DATEDIFF(DAY, GETDATE(), ifd.data_fim) AS dias_para_expirar
FROM INSCRICAO_FEDERATIVA ifd
JOIN INSCRICAO i ON i.id_inscricao = ifd.id_inscricao
JOIN JOGADOR   j ON j.id_jogador   = i.id_jogador
WHERE ifd.estado = 'Aprovada'
  AND ifd.data_fim BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 30, GETDATE())
ORDER BY ifd.data_fim;
GO

-- 4.3.7  Jogadores sem encarregado
SELECT
    j.numero_socio,
    j.nome_completo,
    DATEDIFF(YEAR, j.data_nascimento, GETDATE()) AS idade
FROM JOGADOR j
WHERE j.id_encarregado IS NULL
ORDER BY j.nome_completo;
GO

-- 4.3.8  Receita mensal
SELECT
    YEAR(p.data)   AS ano,
    MONTH(p.data)  AS mes,
    COUNT(*)       AS num_pagamentos,
    SUM(p.valor)   AS receita_total
FROM PAGAMENTO p
GROUP BY YEAR(p.data), MONTH(p.data)
ORDER BY ano, mes;
GO

-- 4.3.9  Alertas pendentes por tipo
SELECT
    a.tipo,
    COUNT(*)                                AS alertas_abertos,
    MIN(a.data_geracao)                     AS mais_antigo,
    MAX(a.data_geracao)                     AS mais_recente
FROM ALERTA a
WHERE a.resolvido = 0
GROUP BY a.tipo
ORDER BY alertas_abertos DESC;
GO


/* =====================================================================
   4.4  TRIGGERS
   ===================================================================== */

-- 4.4.1  trg_GerarAlertaAssiduidade
CREATE OR ALTER TRIGGER trg_GerarAlertaAssiduidade
ON PRESENCA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id_inscricao INT, @taxa DECIMAL(5,2);

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT id_inscricao FROM inserted;
    OPEN cur;
    FETCH NEXT FROM cur INTO @id_inscricao;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @taxa =
            CAST(100.0 * SUM(CASE WHEN estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
                 / NULLIF(SUM(CASE WHEN estado <> 'Pendente' THEN 1 ELSE 0 END),0)
                 AS DECIMAL(5,2))
        FROM PRESENCA
        WHERE id_inscricao = @id_inscricao;

        IF @taxa IS NOT NULL AND @taxa < 50
           AND NOT EXISTS (
               SELECT 1
               FROM ALERTA_ASSIDUIDADE aa
               JOIN ALERTA a ON a.id_alerta = aa.id_alerta
               WHERE aa.id_inscricao = @id_inscricao
                 AND a.resolvido = 0
           )
        BEGIN
            INSERT INTO ALERTA (tipo, data_geracao, resolvido)
            VALUES ('Assiduidade', GETDATE(), 0);

            INSERT INTO ALERTA_ASSIDUIDADE (id_alerta, id_inscricao, taxa_no_momento)
            VALUES (SCOPE_IDENTITY(), @id_inscricao, @taxa);
        END

        FETCH NEXT FROM cur INTO @id_inscricao;
    END

    CLOSE cur;
    DEALLOCATE cur;
END;
GO

-- 4.4.2  trg_MarcarQuotaPaga
CREATE OR ALTER TRIGGER trg_MarcarQuotaPaga
ON PAGAMENTO
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE q
       SET q.estado         = 'Paga',
           q.data_pagamento = CAST(i.data AS DATE)
    FROM QUOTA q
    JOIN inserted i ON i.id_quota = q.id_quota;
END;
GO

-- 4.4.3  trg_GerarAlertaFederativa
CREATE OR ALTER TRIGGER trg_GerarAlertaFederativa
ON INSCRICAO_FEDERATIVA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id_insc_fed INT, @novo_alerta INT;

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT i.id_insc_fed
        FROM inserted i
        WHERE i.estado = 'Aprovada'
          AND i.data_fim IS NOT NULL
          AND DATEDIFF(DAY, GETDATE(), i.data_fim) BETWEEN 0 AND 30
          AND NOT EXISTS (
              SELECT 1
              FROM ALERTA_FEDERATIVA af
              JOIN ALERTA a ON a.id_alerta = af.id_alerta
              WHERE af.id_insc_fed = i.id_insc_fed
                AND a.resolvido = 0
          );

    OPEN cur;
    FETCH NEXT FROM cur INTO @id_insc_fed;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO ALERTA (tipo, data_geracao, resolvido)
        VALUES ('Federativa', GETDATE(), 0);
        SET @novo_alerta = SCOPE_IDENTITY();

        INSERT INTO ALERTA_FEDERATIVA (id_alerta, id_insc_fed, subtipo)
        VALUES (@novo_alerta, @id_insc_fed, 'PorRenovar');

        FETCH NEXT FROM cur INTO @id_insc_fed;
    END

    CLOSE cur;
    DEALLOCATE cur;
END;
GO

-- 4.4.4  trg_CriarPresencasAoInserirTreino
CREATE OR ALTER TRIGGER trg_CriarPresencasAoInserirTreino
ON TREINO
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO PRESENCA (id_inscricao, id_treino, estado)
    SELECT ins.id_inscricao, i.id_treino, 'Pendente'
    FROM inserted i
    JOIN INSCRICAO ins
      ON ins.id_escalao = i.id_escalao
     AND ins.id_epoca   = i.id_epoca
    WHERE ins.estado = 'Ativa'
      AND NOT EXISTS (
            SELECT 1 FROM PRESENCA p
            WHERE p.id_inscricao = ins.id_inscricao
              AND p.id_treino    = i.id_treino
      );
END;
GO

-- 4.4.5  trg_ImpedirPresencaTreinoFuturo
CREATE OR ALTER TRIGGER trg_ImpedirPresencaTreinoFuturo
ON PRESENCA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN TREINO t ON t.id_treino = i.id_treino
        WHERE t.data > CAST(GETDATE() AS DATE)
          AND i.estado <> 'Pendente'
    )
    BEGIN
        RAISERROR('Não é permitido registar uma presença efetiva (Presente/Ausente/Justificada/Atraso) num treino com data futura.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO


/* =====================================================================
   4.5  VIEWS
   ===================================================================== */

-- 4.5.1  vw_JogadoresPorEscalao
CREATE OR ALTER VIEW vw_JogadoresPorEscalao AS
SELECT
    ep.designacao    AS epoca,
    e.nome           AS escalao,
    j.numero_socio,
    j.nome_completo  AS jogador,
    DATEDIFF(YEAR, j.data_nascimento, GETDATE()) AS idade,
    i.estado         AS estado_inscricao
FROM INSCRICAO i
JOIN JOGADOR  j  ON j.id_jogador = i.id_jogador
JOIN ESCALAO  e  ON e.id_escalao = i.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca;
GO

-- 4.5.2  vw_AssiduidadeJogador
CREATE OR ALTER VIEW vw_AssiduidadeJogador AS
SELECT
    ep.designacao   AS epoca,
    j.nome_completo AS jogador,
    e.nome          AS escalao,
    COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END)                          AS treinos_marcados,
    SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)          AS presencas,
    SUM(CASE WHEN p.estado = 'Ausente'     THEN 1 ELSE 0 END)                   AS ausencias,
    SUM(CASE WHEN p.estado = 'Justificada' THEN 1 ELSE 0 END)                   AS justificadas,
    CAST(100.0 * SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
         / NULLIF(COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END),0) AS DECIMAL(5,2)) AS taxa_pct
FROM INSCRICAO i
JOIN JOGADOR j  ON j.id_jogador = i.id_jogador
JOIN ESCALAO e  ON e.id_escalao = i.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca
LEFT JOIN PRESENCA p ON p.id_inscricao = i.id_inscricao
GROUP BY ep.designacao, j.nome_completo, e.nome;
GO

-- 4.5.3  vw_QuotasEmAtraso
CREATE OR ALTER VIEW vw_QuotasEmAtraso AS
SELECT
    j.nome_completo  AS jogador,
    e.nome           AS escalao,
    q.tipo,
    q.mes_referencia,
    q.ano_referencia,
    q.valor,
    q.data_vencimento,
    DATEDIFF(DAY, q.data_vencimento, GETDATE()) AS dias_atraso
FROM QUOTA q
JOIN INSCRICAO i ON i.id_inscricao = q.id_inscricao
JOIN JOGADOR j   ON j.id_jogador   = i.id_jogador
JOIN ESCALAO e   ON e.id_escalao   = i.id_escalao
WHERE q.estado IN ('Pendente','EmAtraso')
  AND q.data_vencimento < CAST(GETDATE() AS DATE);
GO

-- 4.5.4  vw_PresencasPorTreino
CREATE OR ALTER VIEW vw_PresencasPorTreino AS
SELECT
    t.id_treino,
    t.data,
    t.hora_inicio,
    e.nome   AS escalao,
    t.local,
    COUNT(p.id_inscricao)                                                AS total_marcados,
    SUM(CASE WHEN p.estado = 'Presente'   THEN 1 ELSE 0 END)             AS presentes,
    SUM(CASE WHEN p.estado = 'Ausente'    THEN 1 ELSE 0 END)             AS ausentes,
    SUM(CASE WHEN p.estado = 'Justificada'THEN 1 ELSE 0 END)             AS justificadas,
    SUM(CASE WHEN p.estado = 'Atraso'     THEN 1 ELSE 0 END)             AS atrasos,
    SUM(CASE WHEN p.estado = 'Pendente'   THEN 1 ELSE 0 END)             AS pendentes
FROM TREINO t
JOIN ESCALAO e ON e.id_escalao = t.id_escalao
LEFT JOIN PRESENCA p ON p.id_treino = t.id_treino
GROUP BY t.id_treino, t.data, t.hora_inicio, e.nome, t.local;
GO

-- 4.5.5  vw_TreinadoresPorEpoca
CREATE OR ALTER VIEW vw_TreinadoresPorEpoca AS
SELECT
    ep.designacao    AS epoca,
    tr.nome_completo AS treinador,
    tr.certificado_uefa,
    e.nome           AS escalao,
    eet.funcao,
    eet.data_inicio,
    eet.data_fim
FROM ELEMENTO_EQUIPA_TECNICA eet
JOIN TREINADOR tr ON tr.id_treinador = eet.id_treinador
JOIN ESCALAO   e  ON e.id_escalao   = eet.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = eet.id_epoca;
GO

-- 4.5.6  vw_AlertasPendentes
CREATE OR ALTER VIEW vw_AlertasPendentes AS
SELECT
    a.id_alerta,
    a.tipo,
    a.data_geracao,
    CASE
        WHEN aa.id_alerta IS NOT NULL THEN ja.nome_completo
        WHEN af.id_alerta IS NOT NULL THEN jf.nome_completo
    END                                AS jogador,
    CASE
        WHEN aa.id_alerta IS NOT NULL THEN CONCAT('Assiduidade ', aa.taxa_no_momento, '%')
        WHEN af.id_alerta IS NOT NULL THEN CONCAT('Federativa: ', af.subtipo)
    END                                AS detalhe
FROM ALERTA a
LEFT JOIN ALERTA_ASSIDUIDADE aa ON aa.id_alerta = a.id_alerta
LEFT JOIN INSCRICAO        ia   ON ia.id_inscricao = aa.id_inscricao
LEFT JOIN JOGADOR          ja   ON ja.id_jogador   = ia.id_jogador
LEFT JOIN ALERTA_FEDERATIVA af  ON af.id_alerta = a.id_alerta
LEFT JOIN INSCRICAO_FEDERATIVA ifd ON ifd.id_insc_fed = af.id_insc_fed
LEFT JOIN INSCRICAO        ifi  ON ifi.id_inscricao = ifd.id_inscricao
LEFT JOIN JOGADOR          jf   ON jf.id_jogador   = ifi.id_jogador
WHERE a.resolvido = 0;
GO

-- 4.5.7  vw_EscaloesPorAssiduidade
CREATE OR ALTER VIEW vw_EscaloesPorAssiduidade AS
SELECT
    ep.designacao AS epoca,
    e.nome        AS escalao,
    COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END)                       AS total_presencas_marcadas,
    SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)       AS total_efetivas,
    CAST(100.0 * SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
         / NULLIF(COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END),0) AS DECIMAL(5,2)) AS taxa_media_pct
FROM ESCALAO e
JOIN INSCRICAO i ON i.id_escalao = e.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca
LEFT JOIN PRESENCA p ON p.id_inscricao = i.id_inscricao
GROUP BY ep.designacao, e.nome;
GO

-- 4.5.8  vw_JogadoresMaisEmpenhados
CREATE OR ALTER VIEW vw_JogadoresMaisEmpenhados AS
SELECT
    ep.designacao   AS epoca,
    e.nome          AS escalao,
    j.nome_completo AS jogador,
    SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END) AS treinos_frequentados,
    RANK() OVER (
        PARTITION BY ep.designacao, e.nome
        ORDER BY SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END) DESC,
                 j.nome_completo ASC
    ) AS posicao
FROM INSCRICAO i
JOIN JOGADOR j ON j.id_jogador = i.id_jogador
JOIN ESCALAO e ON e.id_escalao = i.id_escalao
JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca = i.id_epoca
LEFT JOIN PRESENCA p ON p.id_inscricao = i.id_inscricao
WHERE i.estado = 'Ativa'
GROUP BY ep.designacao, e.nome, j.nome_completo;
GO


/* =====================================================================
   4.6  PROCEDURES
   ===================================================================== */

-- 4.6.1  sp_InscreverJogador
CREATE OR ALTER PROCEDURE sp_InscreverJogador
    @id_jogador INT,
    @id_escalao INT,
    @id_epoca   INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @idade INT, @min TINYINT, @max TINYINT;
    SELECT @idade = DATEDIFF(YEAR, data_nascimento, GETDATE())
    FROM JOGADOR WHERE id_jogador = @id_jogador;

    SELECT @min = idade_min, @max = idade_max
    FROM ESCALAO WHERE id_escalao = @id_escalao;

    IF @idade NOT BETWEEN @min AND @max
    BEGIN
        RAISERROR('Jogador (%d anos) não tem idade compatível com este escalão (%d-%d).',
                  16, 1, @idade, @min, @max);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM ESCALAO_EPOCA
                   WHERE id_escalao = @id_escalao AND id_epoca = @id_epoca)
    BEGIN
        RAISERROR('Escalão não está ativo nesta época.', 16, 1);
        RETURN;
    END

    INSERT INTO INSCRICAO (id_jogador, id_escalao, id_epoca, estado)
    VALUES (@id_jogador, @id_escalao, @id_epoca, 'Pendente');

    SELECT SCOPE_IDENTITY() AS id_inscricao_criada;
END;
GO

-- 4.6.2  sp_RegistarPresenca
CREATE OR ALTER PROCEDURE sp_RegistarPresenca
    @id_inscricao INT,
    @id_treino    INT,
    @estado       VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM PRESENCA
               WHERE id_inscricao = @id_inscricao AND id_treino = @id_treino)
    BEGIN
        UPDATE PRESENCA
           SET estado = @estado
         WHERE id_inscricao = @id_inscricao AND id_treino = @id_treino;
    END
    ELSE
    BEGIN
        INSERT INTO PRESENCA (id_inscricao, id_treino, estado)
        VALUES (@id_inscricao, @id_treino, @estado);
    END
END;
GO

-- 4.6.3  sp_RegistarPagamento
CREATE OR ALTER PROCEDURE sp_RegistarPagamento
    @id_quota   INT,
    @valor      DECIMAL(8,2),
    @metodo     VARCHAR(15),
    @referencia VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM PAGAMENTO WHERE id_quota = @id_quota)
    BEGIN
        RAISERROR('Esta quota já tem um pagamento associado.', 16, 1);
        RETURN;
    END

    INSERT INTO PAGAMENTO (id_quota, data, valor, metodo, referencia)
    VALUES (@id_quota, GETDATE(), @valor, @metodo, @referencia);

    SELECT SCOPE_IDENTITY() AS id_pagamento_criado;
END;
GO

-- 4.6.4  sp_CalcularAssiduidade
CREATE OR ALTER PROCEDURE sp_CalcularAssiduidade
    @id_jogador INT,
    @id_epoca   INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        j.nome_completo                                                 AS jogador,
        ep.designacao                                                   AS epoca,
        COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END)              AS treinos,
        SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END) AS presencas,
        CAST(100.0 * SUM(CASE WHEN p.estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
             / NULLIF(COUNT(CASE WHEN p.estado <> 'Pendente' THEN 1 END),0)
             AS DECIMAL(5,2))                                           AS taxa_pct
    FROM INSCRICAO i
    JOIN JOGADOR j           ON j.id_jogador = i.id_jogador
    JOIN EPOCA_DESPORTIVA ep ON ep.id_epoca   = i.id_epoca
    LEFT JOIN PRESENCA p     ON p.id_inscricao = i.id_inscricao
    WHERE i.id_jogador = @id_jogador AND i.id_epoca = @id_epoca
    GROUP BY j.nome_completo, ep.designacao;
END;
GO

-- 4.6.5  sp_ListarQuotasEmAtraso
CREATE OR ALTER PROCEDURE sp_ListarQuotasEmAtraso
    @id_jogador INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM vw_QuotasEmAtraso v
    WHERE (@id_jogador IS NULL
           OR v.jogador = (SELECT nome_completo FROM JOGADOR WHERE id_jogador = @id_jogador))
    ORDER BY dias_atraso DESC;
END;
GO

-- 4.6.6  sp_RenovarInscricaoFederativa
CREATE OR ALTER PROCEDURE sp_RenovarInscricaoFederativa
    @id_inscricao  INT,
    @nova_data_fim DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id_insc_fed INT;
    SELECT @id_insc_fed = id_insc_fed
    FROM INSCRICAO_FEDERATIVA WHERE id_inscricao = @id_inscricao;

    IF @id_insc_fed IS NULL
    BEGIN
        RAISERROR('Inscrição federativa não encontrada para esta inscrição.', 16, 1);
        RETURN;
    END

    UPDATE INSCRICAO_FEDERATIVA
       SET data_fim       = @nova_data_fim,
           data_aprovacao = GETDATE(),
           estado         = 'Aprovada'
     WHERE id_insc_fed = @id_insc_fed;

    UPDATE a
       SET a.resolvido      = 1,
           a.data_resolucao = GETDATE()
    FROM ALERTA a
    JOIN ALERTA_FEDERATIVA af ON af.id_alerta = a.id_alerta
    WHERE af.id_insc_fed = @id_insc_fed
      AND a.resolvido = 0;
END;
GO

-- 4.6.7  sp_AdicionarTreino
CREATE OR ALTER PROCEDURE sp_AdicionarTreino
    @id_escalao INT,
    @id_epoca   INT,
    @data       DATE,
    @hora       TIME,
    @duracao    SMALLINT = 90,
    @local      VARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM ESCALAO_EPOCA
                   WHERE id_escalao = @id_escalao AND id_epoca = @id_epoca)
    BEGIN
        RAISERROR('Combinação escalão/época inválida.', 16, 1);
        RETURN;
    END

    INSERT INTO TREINO
        (id_escalao, id_epoca, data, hora_inicio, duracao_minutos, local, estado)
    VALUES
        (@id_escalao, @id_epoca, @data, @hora, @duracao, @local, 'Planeado');

    SELECT SCOPE_IDENTITY() AS id_treino_criado;
END;
GO

-- 4.6.8  sp_ValidarInscricao
CREATE OR ALTER PROCEDURE sp_ValidarInscricao
    @id_inscricao    INT,
    @valor_quota     DECIMAL(8,2) = 80.00,
    @dias_vencimento INT          = 30
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @id_jogador INT, @id_epoca INT, @estado_atual VARCHAR(15);

    SELECT @id_jogador  = id_jogador,
           @id_epoca    = id_epoca,
           @estado_atual= estado
      FROM INSCRICAO
     WHERE id_inscricao = @id_inscricao;

    IF @id_jogador IS NULL
    BEGIN
        RAISERROR('Inscrição %d não encontrada.', 16, 1, @id_inscricao);
        RETURN;
    END

    IF @estado_atual <> 'Pendente'
    BEGIN
        RAISERROR('Só inscrições no estado ''Pendente'' podem ser validadas (estado atual: %s).',
                  16, 1, @estado_atual);
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM QUOTA q
        JOIN INSCRICAO i ON i.id_inscricao = q.id_inscricao
        WHERE i.id_jogador = @id_jogador
          AND q.estado IN ('Pendente','EmAtraso')
    )
    BEGIN
        RAISERROR('O jogador tem quotas em atraso. Regularize antes de validar a nova inscrição.',
                  16, 1);
        RETURN;
    END

    IF EXISTS (
        SELECT 1
        FROM INSCRICAO
        WHERE id_jogador    = @id_jogador
          AND id_epoca      = @id_epoca
          AND id_inscricao <> @id_inscricao
          AND estado        = 'Ativa'
    )
    BEGIN
        RAISERROR('O jogador já tem uma inscrição ATIVA nesta época.', 16, 1);
        RETURN;
    END

    BEGIN TRANSACTION;

        UPDATE INSCRICAO
           SET estado         = 'Ativa',
               data_validacao = GETDATE()
         WHERE id_inscricao   = @id_inscricao;

        INSERT INTO QUOTA
            (id_inscricao, tipo, valor, mes_referencia, ano_referencia,
             data_vencimento, estado)
        VALUES
            (@id_inscricao, 'Inscricao', @valor_quota, NULL, YEAR(GETDATE()),
             DATEADD(DAY, @dias_vencimento, CAST(GETDATE() AS DATE)), 'Pendente');

    COMMIT TRANSACTION;

    SELECT @id_inscricao AS id_inscricao_validada,
           SCOPE_IDENTITY() AS id_quota_inicial;
END;
GO


/* =====================================================================
   4.7  FUNCTIONS
   ===================================================================== */

-- 4.7.1  fn_CalcularIdade
CREATE OR ALTER FUNCTION fn_CalcularIdade
(
    @data_nascimento DATE,
    @data_ref        DATE = NULL
)
RETURNS INT
AS
BEGIN
    DECLARE @ref DATE = ISNULL(@data_ref, CAST(GETDATE() AS DATE));
    DECLARE @idade INT = DATEDIFF(YEAR, @data_nascimento, @ref);

    IF (MONTH(@data_nascimento) > MONTH(@ref))
       OR (MONTH(@data_nascimento) = MONTH(@ref) AND DAY(@data_nascimento) > DAY(@ref))
        SET @idade = @idade - 1;

    RETURN @idade;
END;
GO

-- 4.7.2  fn_TaxaAssiduidade
CREATE OR ALTER FUNCTION fn_TaxaAssiduidade
(
    @id_inscricao INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @taxa DECIMAL(5,2);

    SELECT @taxa =
        CAST(100.0 * SUM(CASE WHEN estado IN ('Presente','Atraso') THEN 1 ELSE 0 END)
             / NULLIF(SUM(CASE WHEN estado <> 'Pendente' THEN 1 ELSE 0 END),0)
             AS DECIMAL(5,2))
    FROM PRESENCA
    WHERE id_inscricao = @id_inscricao;

    RETURN ISNULL(@taxa, 0);
END;
GO

-- 4.7.3  fn_TotalQuotasEmDivida
CREATE OR ALTER FUNCTION fn_TotalQuotasEmDivida
(
    @id_jogador INT
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @total DECIMAL(10,2);

    SELECT @total = SUM(q.valor)
    FROM QUOTA q
    JOIN INSCRICAO i ON i.id_inscricao = q.id_inscricao
    WHERE i.id_jogador = @id_jogador
      AND q.estado IN ('Pendente','EmAtraso')
      AND q.data_vencimento < CAST(GETDATE() AS DATE);

    RETURN ISNULL(@total, 0);
END;
GO
