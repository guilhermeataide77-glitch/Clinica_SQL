-- Banco clinica_medica (MySQL/MariaDB - XAMPP) - versao simples, dados ficticios
DROP DATABASE IF EXISTS clinica_medica;
CREATE DATABASE clinica_medica CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinica_medica;
SET NAMES utf8mb4;

CREATE TABLE USUARIO (
  CPF CHAR(11) NOT NULL,
  Nome VARCHAR(128) NOT NULL,
  data_nasc DATE NOT NULL,
  email VARCHAR(100) NOT NULL,
  Senha_Hash VARCHAR(255) NOT NULL,
  PRIMARY KEY (CPF),
  CONSTRAINT chk_usuario_cpf CHECK (CPF REGEXP '^[0-9]{11}$'),
  CONSTRAINT chk_usuario_email CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

CREATE TABLE USUARIO_TELEFONE (
  CPF CHAR(11) NOT NULL,
  telefone VARCHAR(20) NOT NULL,
  PRIMARY KEY (CPF, telefone),
  FOREIGN KEY (CPF) REFERENCES USUARIO(CPF) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ESPECIALIDADE (
  especialidade_id INT NOT NULL AUTO_INCREMENT,
  Nome VARCHAR(64) NOT NULL UNIQUE,
  `desc` VARCHAR(255) NULL,
  PRIMARY KEY (especialidade_id)
) ENGINE=InnoDB;

CREATE TABLE MEDICO (
  CPF CHAR(11) NOT NULL,
  CRM VARCHAR(20) NOT NULL UNIQUE,
  PRIMARY KEY (CPF),
  FOREIGN KEY (CPF) REFERENCES USUARIO(CPF) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE MEDICO_ESPECIALIDADE (
  medico_cpf CHAR(11) NOT NULL,
  especialidade_id INT NOT NULL,
  PRIMARY KEY (medico_cpf, especialidade_id),
  FOREIGN KEY (medico_cpf) REFERENCES MEDICO(CPF) ON DELETE CASCADE,
  FOREIGN KEY (especialidade_id) REFERENCES ESPECIALIDADE(especialidade_id)
) ENGINE=InnoDB;

CREATE TABLE PACIENTE (
  CPF CHAR(11) NOT NULL,
  cep CHAR(8) NOT NULL,
  rua VARCHAR(128) NOT NULL,
  PRIMARY KEY (CPF),
  FOREIGN KEY (CPF) REFERENCES USUARIO(CPF) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PRONTUARIO (
  prontuario_id INT NOT NULL AUTO_INCREMENT,
  data_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  paciente_cpf CHAR(11) NOT NULL,
  PRIMARY KEY (prontuario_id),
  FOREIGN KEY (paciente_cpf) REFERENCES PACIENTE(CPF)
) ENGINE=InnoDB;

CREATE TABLE HORARIO (
  horario_id INT NOT NULL AUTO_INCREMENT,
  dia_atendimento DATE NOT NULL,
  hora_inicio TIME NOT NULL,
  hora_fim TIME NOT NULL,
  disponivel BOOLEAN NOT NULL DEFAULT TRUE COMMENT '1=Livre, 0=Ocupado',
  medico_cpf CHAR(11) NOT NULL,
  PRIMARY KEY (horario_id),
  FOREIGN KEY (medico_cpf) REFERENCES MEDICO(CPF),
  CONSTRAINT chk_horario CHECK (hora_fim > hora_inicio)
) ENGINE=InnoDB;

CREATE TABLE CONSULTA (
  consulta_id INT NOT NULL AUTO_INCREMENT,
  medico_cpf CHAR(11) NOT NULL,
  paciente_cpf CHAR(11) NOT NULL,
  prontuario_id INT NOT NULL,
  PRIMARY KEY (consulta_id),
  FOREIGN KEY (medico_cpf) REFERENCES MEDICO(CPF),
  FOREIGN KEY (paciente_cpf) REFERENCES PACIENTE(CPF),
  FOREIGN KEY (prontuario_id) REFERENCES PRONTUARIO(prontuario_id)
) ENGINE=InnoDB;

CREATE TABLE CONSULTA_HORARIO (
  consulta_id INT NOT NULL,
  horario_id INT NOT NULL,
  PRIMARY KEY (consulta_id, horario_id),
  FOREIGN KEY (consulta_id) REFERENCES CONSULTA(consulta_id) ON DELETE CASCADE,
  FOREIGN KEY (horario_id) REFERENCES HORARIO(horario_id)
) ENGINE=InnoDB;

CREATE TABLE RECEITA (
  receita_id INT NOT NULL AUTO_INCREMENT,
  `desc` VARCHAR(128) NOT NULL,
  consulta_id INT NOT NULL,
  PRIMARY KEY (receita_id),
  FOREIGN KEY (consulta_id) REFERENCES CONSULTA(consulta_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PAGAMENTO (
  pagamento_id INT NOT NULL AUTO_INCREMENT,
  valor DECIMAL(10,2) NOT NULL,
  metodo VARCHAR(32) NOT NULL,
  status VARCHAR(20) NOT NULL,
  consulta_id INT NOT NULL,
  PRIMARY KEY (pagamento_id),
  FOREIGN KEY (consulta_id) REFERENCES CONSULTA(consulta_id) ON DELETE CASCADE,
  CONSTRAINT chk_pag_valor CHECK (valor > 0)
) ENGINE=InnoDB;

-- ================= DADOS =================

INSERT INTO USUARIO (CPF, Nome, data_nasc, email, Senha_Hash) VALUES
('10000000001', 'Ana Lima',   '1980-03-10', 'ana@email.com',   'hash001'),
('10000000002', 'Bruno Reis', '1975-07-22', 'bruno@email.com', 'hash002'),
('10000000003', 'Carla Dias', '1985-11-05', 'carla@email.com', 'hash003'),
('20000000001', 'Davi Melo',  '1995-01-15', 'davi@email.com',  'hash004'),
('20000000002', 'Eva Souza',  '1990-06-30', 'eva@email.com',   'hash005'),
('20000000003', 'Caio Alves', '2000-09-12', 'caio@email.com',  'hash006'),
('20000000004', 'Lia Rocha',  '1988-12-01', 'lia@email.com',   'hash007'),
('20000000005', 'Rui Costa',  '1970-04-18', 'rui@email.com',   'hash008'),
('20000000006', 'Ivo Nunes',  '2010-08-25', 'ivo@email.com',   'hash009'),
('20000000007', 'Bia Pires',  '1999-02-14', 'bia@email.com',   'hash010');

INSERT INTO USUARIO_TELEFONE (CPF, telefone) VALUES
('10000000001', '(83) 99111-0001'),
('10000000002', '(83) 99111-0002'),
('10000000003', '(83) 99111-0003'),
('20000000001', '(83) 99222-0001'),
('20000000002', '(83) 99222-0002'),
('20000000003', '(83) 99222-0003'),
('20000000004', '(83) 99222-0004'),
('20000000005', '(83) 99222-0005'),
('20000000006', '(83) 99222-0006'),
('20000000007', '(83) 99222-0007');

INSERT INTO ESPECIALIDADE (especialidade_id, Nome, `desc`) VALUES
(1, 'Cardiologia',   'Coracao e circulacao'),
(2, 'Pediatria',     'Criancas e adolescentes'),
(3, 'Dermatologia',  'Pele, cabelo e unhas'),
(4, 'Ortopedia',     'Ossos e articulacoes'),
(5, 'Clinica Geral', 'Atendimento geral');

INSERT INTO MEDICO (CPF, CRM) VALUES
('10000000001', 'CRM-PB 1001'),
('10000000002', 'CRM-PB 1002'),
('10000000003', 'CRM-PB 1003');

INSERT INTO MEDICO_ESPECIALIDADE (medico_cpf, especialidade_id) VALUES
('10000000001', 1),
('10000000002', 2),
('10000000003', 5),
('10000000003', 3);

INSERT INTO PACIENTE (CPF, cep, rua) VALUES
('20000000001', '58400001', 'Rua A, 10'),
('20000000002', '58400002', 'Rua B, 20'),
('20000000003', '58400003', 'Rua C, 30'),
('20000000004', '58400004', 'Rua D, 40'),
('20000000005', '58400005', 'Rua E, 50'),
('20000000006', '58400006', 'Rua F, 60'),
('20000000007', '58400007', 'Rua G, 70');

INSERT INTO PRONTUARIO (prontuario_id, data_registro, paciente_cpf) VALUES
(1, '2026-01-10 09:00:00', '20000000001'),
(2, '2026-02-12 10:30:00', '20000000002'),
(3, '2026-03-05 14:00:00', '20000000003'),
(4, '2026-04-20 08:15:00', '20000000004'),
(5, '2026-05-18 16:45:00', '20000000005'),
(6, '2026-06-22 11:00:00', '20000000006'),
(7, '2026-07-30 15:30:00', '20000000007');

INSERT INTO HORARIO (horario_id, dia_atendimento, hora_inicio, hora_fim, disponivel, medico_cpf) VALUES
(1,  '2026-11-20', '08:00:00', '08:30:00', 0, '10000000001'),
(2,  '2026-11-20', '08:30:00', '09:00:00', 0, '10000000001'),
(3,  '2026-11-20', '09:00:00', '09:30:00', 1, '10000000001'),
(4,  '2026-11-21', '09:00:00', '09:30:00', 0, '10000000002'),
(5,  '2026-11-21', '09:30:00', '10:00:00', 1, '10000000002'),
(6,  '2026-11-22', '14:00:00', '14:30:00', 0, '10000000003'),
(7,  '2026-11-22', '14:30:00', '15:00:00', 1, '10000000003'),
(8,  '2026-11-26', '08:00:00', '08:30:00', 0, '10000000001'),
(9,  '2026-11-27', '10:00:00', '10:30:00', 0, '10000000002'),
(10, '2026-11-28', '15:00:00', '15:30:00', 1, '10000000003');

INSERT INTO CONSULTA (consulta_id, medico_cpf, paciente_cpf, prontuario_id) VALUES
(1, '10000000001', '20000000001', 1),
(2, '10000000002', '20000000002', 2),
(3, '10000000003', '20000000003', 3),
(4, '10000000001', '20000000004', 4),
(5, '10000000002', '20000000005', 5);

INSERT INTO CONSULTA_HORARIO (consulta_id, horario_id) VALUES
(1, 1), (1, 2), (2, 4), (3, 6), (4, 8), (5, 9);

INSERT INTO RECEITA (`desc`, consulta_id) VALUES
('Dipirona 500mg, 1 comp. a cada 6h', 1),
('Losartana 50mg, 1 comp. ao dia', 1),
('Amoxicilina 500mg, 8 em 8h por 7 dias', 2),
('Loratadina 10mg, 1 comp. ao dia', 3);

INSERT INTO PAGAMENTO (valor, metodo, status, consulta_id) VALUES
(500.00, 'Pix',               'Pago',     1),
(180.00, 'Cartao de Credito', 'Pago',     2),
(150.00, 'Dinheiro',          'Pago',     3),
(250.00, 'Pix',               'Pendente', 4),
(180.00, 'Convenio',          'Pendente', 5);

-- ================= CONSULTAS DE EXEMPLO =================
-- SELECT u.Nome, m.CRM, e.Nome AS especialidade
--   FROM MEDICO m JOIN USUARIO u ON u.CPF = m.CPF
--   JOIN MEDICO_ESPECIALIDADE me ON me.medico_cpf = m.CPF
--   JOIN ESPECIALIDADE e ON e.especialidade_id = me.especialidade_id;
--
-- SELECT c.consulta_id, up.Nome AS paciente, um.Nome AS medico, p.valor, p.status
--   FROM CONSULTA c
--   JOIN USUARIO up ON up.CPF = c.paciente_cpf
--   JOIN USUARIO um ON um.CPF = c.medico_cpf
--   JOIN PAGAMENTO p ON p.consulta_id = c.consulta_id;
