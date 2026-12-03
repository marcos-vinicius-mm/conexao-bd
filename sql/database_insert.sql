-- Monitoramento Ambiental Colaborativo - dados de exemplo (ficticios)
-- Rodar depois do 01_create.sql, em um banco recem-criado.

SET client_encoding = 'UTF8';

INSERT INTO usuario (nome, email, senha, perfil, cidade, telefone, ativo, data_cadastro) VALUES
('Ana Beatriz Lima',  'ana.lima@example.com',   'hash_fake_01', 'administrador', 'Quixadá',      '88999110001', TRUE, '2026-01-10'),
('Bruno Carvalho',    'bruno.carv@example.com', 'hash_fake_02', 'moderador',     'Quixadá',      '88999110002', TRUE, '2026-01-15'),
('Carla Menezes',     'carla.men@example.com',  'hash_fake_03', 'moderador',     'Quixeramobim', '88999110003', TRUE, '2026-01-20'),
('Diego Albuquerque', 'diego.alb@example.com',  'hash_fake_04', 'representante', 'Quixadá',      '88999110004', TRUE, '2026-02-01'),
('Eduarda Souza',     'eduarda.s@example.com',  'hash_fake_05', 'cidadao',       'Quixadá',      '88999110005', TRUE, '2026-02-10'),
('Felipe Rocha',      'felipe.r@example.com',   'hash_fake_06', 'cidadao',       'Quixadá',      NULL,          TRUE, '2026-02-12'),
('Gabriela Nogueira', 'gabi.nog@example.com',   'hash_fake_07', 'cidadao',       'Banabuiú',     '88999110007', TRUE, '2026-03-03'),
('Hugo Pereira',      'hugo.per@example.com',   'hash_fake_08', 'cidadao',       'Quixeramobim', '88999110008', TRUE, '2026-03-18');

INSERT INTO categoria (nome, descricao) VALUES
('Descarte irregular de lixo', 'Lixo, entulho ou resíduos descartados em local inadequado'),
('Desmatamento',               'Retirada ilegal de vegetação nativa'),
('Poluição da água',           'Esgoto, resíduos ou produtos contaminando rios e açudes'),
('Queimada',                   'Fogo em vegetação ou resíduos'),
('Maus-tratos a animais',      'Abandono ou agressão a animais silvestres e domésticos'),
('Poluição sonora',            'Ruído excessivo em áreas de preservação ou residenciais');

INSERT INTO localizacao (rua, numero, bairro, complemento, cidade, estado, cep, ponto_referencia, latitude, longitude) VALUES
('Rua Sete de Setembro', '120', 'Centro',            NULL,    'Quixadá',      'CE', '63900000', 'Próximo à praça central',       -4.971400, -39.015300),
('Av. Plácido Castelo',  'S/N', 'Campo Novo',        NULL,    'Quixadá',      'CE', '63900100', 'Margem do açude Cedro',         -4.965000, -39.020000),
('Rua das Palmeiras',    '45',  'Planalto Renascer', 'Fundos','Quixadá',      'CE', '63900200', NULL,                            NULL,      NULL),
('Estrada do Monólito',  'S/N', 'Zona Rural',        NULL,    'Quixadá',      'CE', '63900300', 'Perto do Monólito Santa Maria', -4.940000, -39.050000),
('Rua João Paulo II',    '300', 'Centro',            NULL,    'Quixeramobim', 'CE', '63800000', 'Em frente ao mercado',          -5.199000, -39.292000),
('Rua da Serra',         '10',  'Centro',            NULL,    'Banabuiú',     'CE', '63960000', 'Próximo ao rio Banabuiú',       -5.306000, -38.918000);

INSERT INTO orgao (nome, tipo, cidade_atuacao, email, telefone) VALUES
('Secretaria Municipal de Meio Ambiente de Quixadá', 'Secretaria municipal', 'Quixadá',      'meioambiente.quixada@example.com',      '8830000001'),
('Superintendência Estadual do Meio Ambiente',       'Órgão estadual',       'Quixadá',      'sema.regional@example.com',             '8830000002'),
('Secretaria de Meio Ambiente de Quixeramobim',      'Secretaria municipal', 'Quixeramobim', 'meioambiente.quixeramobim@example.com', NULL),
('Corpo de Bombeiros - 8ª Companhia',                'Defesa civil',         'Quixadá',      NULL,                                    '193');

INSERT INTO ocorrencia (titulo, descricao, data_fato, hora_fato, data_registro, situacao, id_usuario, id_categoria, id_localizacao) VALUES
('Lixo acumulado na calçada',       'Montes de lixo doméstico há mais de uma semana na calçada.',       '2026-10-02', '08:30', '2026-10-02 09:10', 'Registrada',  5, 1, 1),
('Esgoto correndo para o açude',    'Cano rompido despejando esgoto na margem do açude.',               '2026-10-05', '15:00', '2026-10-05 16:20', 'Registrada',  6, 3, 2),
('Desmatamento em área de mata',    'Retirada de árvores com máquinas em terreno próximo ao bairro.',   '2026-10-08', '07:15', '2026-10-08 10:00', 'Em análise',  7, 2, 3),
('Entulho jogado na estrada',       'Caminhão despejando entulho na estrada rural.',                    '2026-10-10', '18:40', '2026-10-11 08:00', 'Encaminhada', 5, 1, 4),
('Queimada em terreno baldio',      'Fogo em mato seco ameaçando casas vizinhas.',                      '2026-09-12', '14:00', '2026-09-12 14:30', 'Resolvida',   8, 4, 5),
('Cachorro abandonado e machucado', 'Animal ferido e abandonado na rua.',                               '2026-09-20', '19:00', '2026-09-20 20:00', 'Resolvida',   6, 5, 1),
('Lixo na calçada (duplicada)',     'Mesma situação da ocorrência 1, registrada em duplicidade.',       '2026-10-02', '09:00', '2026-10-03 11:00', 'Arquivada',   7, 1, 2),
('Som alto em área de preservação', 'Festa com som muito alto próximo ao rio durante a madrugada.',     '2026-10-15', '23:30', '2026-10-16 08:45', 'Encaminhada', 8, 6, 6);

INSERT INTO evidencia (id_ocorrencia, id, tipo, arquivo, legenda, data_envio, id_usuario) VALUES
(1, 1, 'imagem',    'uploads/oc1_foto1.jpg', 'Lixo na calçada',    '2026-10-02', 5),
(1, 2, 'imagem',    'uploads/oc1_foto2.jpg', NULL,                 '2026-10-02', 5),
(2, 1, 'imagem',    'uploads/oc2_foto1.jpg', 'Cano rompido',       '2026-10-05', 6),
(3, 1, 'imagem',    'uploads/oc3_foto1.jpg', 'Árvores cortadas',   '2026-10-08', 7),
(3, 2, 'documento', 'uploads/oc3_laudo.pdf', 'Laudo de vizinho',   '2026-10-09', 7),
(4, 1, 'imagem',    'uploads/oc4_foto1.jpg', 'Entulho na estrada', '2026-10-10', 5),
(5, 1, 'imagem',    'uploads/oc5_foto1.jpg', 'Fogo no terreno',    '2026-09-12', 8),
(8, 1, 'documento', 'uploads/oc8_audio.pdf', 'Registro do ruído',  '2026-10-16', 8);

-- comentarios so em ocorrencias que ainda nao foram encerradas
INSERT INTO comentario (texto, data_hora, id_usuario, id_ocorrencia) VALUES
('Passei lá hoje e o lixo continua.',                '2026-10-04 10:00', 6, 1),
('Já aconteceu outras vezes nesse ponto.',           '2026-10-04 18:30', 7, 1),
('O mau cheiro está forte na região do açude.',      '2026-10-06 08:00', 5, 2),
('Vi as máquinas trabalhando ontem à tarde.',        '2026-10-09 09:20', 5, 3),
('Equipe da secretaria foi ao local.',               '2026-10-12 14:00', 2, 4),
('O barulho começou às 22h e foi até 4h da manhã.',  '2026-10-16 12:00', 6, 8);

-- ninguem confirma a propria ocorrencia
INSERT INTO confirmacao (id_usuario, id_ocorrencia, data) VALUES
(6, 1, '2026-10-03'), (7, 1, '2026-10-03'), (8, 1, '2026-10-04'),
(5, 2, '2026-10-06'), (7, 2, '2026-10-06'),
(5, 3, '2026-10-09'), (6, 3, '2026-10-09'), (8, 3, '2026-10-10'),
(6, 4, '2026-10-11'), (7, 4, '2026-10-12'),
(5, 5, '2026-09-13'), (6, 5, '2026-09-13');

-- as denuncias entram como Pendente e depois sao julgadas
INSERT INTO denuncia (motivo, observacao, status, data_denuncia, id_usuario, id_ocorrencia) VALUES
('duplicada', 'É a mesma ocorrência 1.',       'Pendente', '2026-10-03', 5, 7),
('ofensiva',  'Texto com ofensas a moradores.', 'Pendente', '2026-10-07', 7, 2),
('falsa',     'Não vi nada disso no local.',    'Pendente', '2026-10-10', 8, 1);

-- ao ficar Procedente, o gatilho marca a ocorrencia 7 como removida
UPDATE denuncia SET status = 'Procedente'   WHERE id_usuario = 5 AND id_ocorrencia = 7;
UPDATE denuncia SET status = 'Improcedente' WHERE id_usuario = 7 AND id_ocorrencia = 2;
-- a denuncia da ocorrencia 1 continua Pendente

INSERT INTO historico_situacao (situacao_anterior, situacao_nova, justificativa, data_hora, id_ocorrencia, id_usuario) VALUES
('Registrada',  'Em análise',  NULL,                                   '2026-10-09 09:00', 3, 2),
('Registrada',  'Em análise',  NULL,                                   '2026-10-11 10:00', 4, 2),
('Em análise',  'Encaminhada', 'Enviada à Secretaria de Meio Ambiente', '2026-10-12 11:00', 4, 2),
('Registrada',  'Em análise',  NULL,                                   '2026-09-12 15:00', 5, 3),
('Em análise',  'Encaminhada', 'Enviada ao Corpo de Bombeiros',        '2026-09-12 15:30', 5, 3),
('Encaminhada', 'Resolvida',   'Fogo controlado pelos bombeiros',      '2026-09-13 09:00', 5, 3),
('Registrada',  'Em análise',  NULL,                                   '2026-09-21 09:00', 6, 2),
('Em análise',  'Encaminhada', 'Enviada ao órgão estadual',            '2026-09-22 09:00', 6, 2),
('Encaminhada', 'Resolvida',   'Animal resgatado e adotado',           '2026-09-28 16:00', 6, 2),
('Registrada',  'Arquivada',   'Ocorrência duplicada da nº 1',         '2026-10-04 10:00', 7, 2),
('Registrada',  'Em análise',  NULL,                                   '2026-10-17 09:00', 8, 3),
('Em análise',  'Encaminhada', 'Enviada à Secretaria de Quixeramobim', '2026-10-18 09:00', 8, 3);

-- encaminhamentos das ocorrencias 4 e 8 ficam em aberto; os outros ja tiveram retorno
INSERT INTO encaminhamento (data_envio, providencia, data_retorno, resultado, id_ocorrencia, id_orgao) VALUES
('2026-10-12', 'Vistoria e limpeza da estrada',     NULL,         NULL,                                     4, 1),
('2026-10-18', 'Fiscalização do ruído',             NULL,         NULL,                                     8, 3),
('2026-09-12', 'Combate ao fogo',                   '2026-09-13', 'Fogo extinto sem feridos',               5, 4),
('2026-09-22', 'Resgate e atendimento veterinário', '2026-09-28', 'Animal resgatado e encaminhado a adoção', 6, 2);

INSERT INTO acao_preservacao (nome, descricao, tipo, data_hora, limite_participantes, situacao, id_responsavel, id_localizacao, id_ocorrencia) VALUES
('Mutirão de limpeza do Centro',   'Recolhimento de lixo nas calçadas do centro.',    'Mutirão de limpeza', '2026-09-27 08:00', 20,   'Agendada', 2, 1, 5),
('Plantio de mudas no Cedro',      'Plantio de espécies nativas na margem do açude.', 'Plantio',            '2026-12-20 07:30', 30,   'Agendada', 4, 2, NULL),
('Limpeza da estrada do Monólito', 'Retirada de entulho da estrada rural.',           'Mutirão de limpeza', '2026-12-12 08:00', 3,    'Agendada', 3, 4, 4),
('Palestra sobre ruído urbano',    'Conversa sobre poluição sonora (cancelada).',     'Palestra',           '2026-11-20 19:00', NULL, 'Agendada', 2, 6, 8);

-- as inscricoes entram com a acao ainda Agendada (o gatilho confere situacao e vagas)
INSERT INTO participacao (id_usuario, id_acao, data_inscricao, presente) VALUES
(5, 1, '2026-09-20', NULL), (6, 1, '2026-09-21', NULL), (7, 1, '2026-09-22', NULL),
(5, 2, '2026-11-02', NULL), (8, 2, '2026-11-05', NULL),
(5, 3, '2026-11-10', NULL), (6, 3, '2026-11-10', NULL), (7, 3, '2026-11-11', NULL),
(6, 4, '2026-11-01', NULL);

-- depois a acao 1 acontece (presencas) e a acao 4 e cancelada
UPDATE participacao SET presente = TRUE  WHERE id_acao = 1 AND id_usuario IN (5, 6);
UPDATE participacao SET presente = FALSE WHERE id_acao = 1 AND id_usuario = 7;
UPDATE acao_preservacao SET situacao = 'Realizada' WHERE id = 1;
UPDATE acao_preservacao SET situacao = 'Cancelada' WHERE id = 4;
