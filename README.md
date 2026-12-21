# 🏥 Banco de Dados — Clínica Médica

Banco de dados relacional desenvolvido em **MySQL/MariaDB**, com dados fictícios, para representar o funcionamento básico de uma clínica médica. O projeto contempla o gerenciamento de usuários, médicos, pacientes, especialidades, prontuários, agendamentos, consultas, prescrições e pagamentos.

O script foi elaborado para fins didáticos, permitindo demonstrar conceitos de modelagem relacional, normalização, integridade referencial e utilização de comandos SQL.

## 📋 Visão geral

| Característica | Descrição |
|---|---|
| Nome do banco | `clinica_medica` |
| SGBD | MySQL / MariaDB |
| Codificação | `utf8mb4` |
| Collation | `utf8mb4_unicode_ci` |
| Storage Engine | InnoDB |
| Integridade | Chaves primárias, estrangeiras e restrições `CHECK` |

### Dados disponíveis

O banco contém os seguintes registros fictícios:

- **10 usuários:** 3 médicos e 7 pacientes.
- **5 especialidades médicas:** incluindo um médico associado a duas especialidades.
- **7 prontuários:** vinculados aos pacientes.
- **10 horários:** utilizados para representar a disponibilidade da agenda.
- **5 consultas:** relacionando médicos, pacientes e prontuários.
- **4 receitas:** contendo prescrições médicas.
- **5 pagamentos:** com informações de valores, métodos e situações de pagamento.

O script também disponibiliza duas consultas SQL comentadas ao final do arquivo, utilizadas para exemplificar a recuperação de informações do banco.

## 🗂️ Estrutura do banco de dados

O modelo é composto por 11 tabelas, organizadas de acordo com suas respectivas responsabilidades e relacionamentos.

| Tabela | Chave primária | Descrição |
|---|---|---|
| `USUARIO` | CPF | Armazena os dados pessoais e de acesso dos usuários. |
| `USUARIO_TELEFONE` | CPF + telefone | Permite associar múltiplos telefones a um usuário. |
| `ESPECIALIDADE` | especialidade_id | Armazena as especialidades médicas disponíveis. |
| `MEDICO` | CPF | Registra os dados profissionais dos médicos, incluindo o CRM. |
| `MEDICO_ESPECIALIDADE` | medico_cpf + especialidade_id | Implementa o relacionamento N:N entre médicos e especialidades. |
| `PACIENTE` | CPF | Armazena informações específicas dos pacientes, incluindo endereço. |
| `PRONTUARIO` | prontuario_id | Mantém os registros clínicos dos pacientes. |
| `HORARIO` | horario_id | Representa os intervalos de horários disponíveis na agenda. |
| `CONSULTA` | consulta_id | Registra as consultas realizadas ou agendadas. |
| `CONSULTA_HORARIO` | consulta_id + horario_id | Relaciona consultas aos respectivos horários. |
| `RECEITA` | receita_id | Armazena as prescrições médicas associadas às consultas. |
| `PAGAMENTO` | pagamento_id | Registra os pagamentos e seus respectivos status. |

### 🔗 Relacionamentos e integridade

O banco utiliza chaves estrangeiras para estabelecer os relacionamentos entre as entidades e preservar a integridade referencial.

Entre os principais relacionamentos, destacam-se:

- **USUARIO → MEDICO:** especialização de usuários que possuem cadastro médico.
- **USUARIO → PACIENTE:** especialização de usuários cadastrados como pacientes.
- **MEDICO ↔ ESPECIALIDADE:** relacionamento muitos-para-muitos (N:N).
- **PACIENTE → PRONTUARIO:** associação dos prontuários aos pacientes.
- **CONSULTA:** relacionamento entre médico, paciente e prontuário.
- **CONSULTA ↔ HORARIO:** permite associar mais de um intervalo de horário a uma consulta.
- **CONSULTA → RECEITA:** associação das prescrições às consultas.
- **CONSULTA → PAGAMENTO:** associação dos registros financeiros às consultas.

Também são utilizadas restrições `CHECK` para validar determinadas informações, como CPF, horários e valores de pagamento.

## ⚙️ Como executar o projeto

### Pré-requisitos

- XAMPP instalado.
- MySQL ou MariaDB em execução.
- phpMyAdmin ou terminal MySQL.
- Arquivo `clinica_medica.sql`.

### 1. Iniciar o servidor

Abra o painel de controle do XAMPP e inicie o serviço **MySQL**.

### 2. Importar o banco de dados

Existem duas maneiras de executar o script:

**Opção A — phpMyAdmin**

1. Acesse `http://localhost/phpmyadmin`.
2. Entre na aba **SQL**.
3. Abra o arquivo `clinica_medica.sql` e copie seu conteúdo.
4. Cole o código no campo de consulta SQL.
5. Execute o script.

**Opção B — Terminal**

Na pasta em que o arquivo SQL está localizado, execute:

```bash
mysql -u root -p < clinica_medica.sql
```

Caso o usuário `root` não possua senha configurada, basta pressionar Enter quando solicitado.

### ⚠️ Atenção antes da execução

O script contém o comando:

```sql
DROP DATABASE IF EXISTS clinica_medica;
```

Esse comando exclui o banco de dados existente antes de recriá-lo. Portanto, qualquer versão anterior de `clinica_medica` será apagada, incluindo seus dados.

## 🔎 Exemplos de consultas SQL

### 1. Listar médicos e suas especialidades

Recupera o nome dos médicos, seus respectivos registros profissionais (CRM) e as especialidades às quais estão associados.

```sql
SELECT
    u.Nome,
    m.CRM,
    e.Nome AS especialidade
FROM MEDICO m
JOIN USUARIO u
    ON u.CPF = m.CPF
JOIN MEDICO_ESPECIALIDADE me
    ON me.medico_cpf = m.CPF
JOIN ESPECIALIDADE e
    ON e.especialidade_id = me.especialidade_id;
```

### 2. Consultar o resumo financeiro das consultas

Apresenta o identificador da consulta, o nome do paciente, o nome do médico, o valor registrado e a situação do pagamento.

```sql
SELECT
    c.consulta_id,
    up.Nome AS paciente,
    um.Nome AS medico,
    p.valor,
    p.status
FROM CONSULTA c
JOIN USUARIO up
    ON up.CPF = c.paciente_cpf
JOIN USUARIO um
    ON um.CPF = c.medico_cpf
JOIN PAGAMENTO p
    ON p.consulta_id = c.consulta_id;
```

## ⚠️ Considerações e limitações

Este projeto possui finalidade acadêmica e demonstrativa. Algumas funcionalidades foram simplificadas para facilitar a compreensão da estrutura e dos relacionamentos do banco de dados.

**1. Armazenamento de senhas**

A coluna `Senha_Hash` contém valores fictícios (`hash001`, `hash002` etc.). Em uma aplicação real, as senhas devem ser protegidas utilizando algoritmos apropriados de hashing, como Argon2id ou bcrypt.

**2. Controle de disponibilidade dos horários**

O atributo `HORARIO.disponivel` não é atualizado automaticamente por meio de triggers quando um horário é associado a uma consulta na tabela `CONSULTA_HORARIO`.

Assim, os valores de disponibilidade representam uma simulação e podem não refletir automaticamente os relacionamentos existentes. Por exemplo, o horário 10 está marcado como disponível, enquanto os demais seguem o estado simulado no conjunto de dados.

**3. Integridade dos prontuários**

A tabela `CONSULTA` armazena separadamente `paciente_cpf` e `prontuario_id`. Atualmente, não existe uma restrição que garanta diretamente que o prontuário informado pertence ao mesmo paciente associado à consulta.

**4. Compatibilidade das restrições CHECK**

As restrições `CHECK` são efetivamente aplicadas em versões recentes do MySQL (8.0.16 ou superior) e do MariaDB (10.2.1 ou superior). Em versões mais antigas, essas restrições podem ser ignoradas.

## 🛠️ Tecnologias utilizadas

- **MySQL / MariaDB:** gerenciamento do banco de dados relacional.
- **XAMPP:** ambiente local de desenvolvimento.
- **phpMyAdmin:** administração e execução de consultas SQL.
- **SQL:** linguagem utilizada para definição, manipulação e consulta dos dados.

## 🎓 Finalidade acadêmica

Projeto desenvolvido para fins de estudo de Banco de Dados, com foco na aplicação prática dos conceitos de:

- Modelagem de bancos de dados relacionais.
- Entidades, atributos e relacionamentos.
- Chaves primárias e estrangeiras.
- Relacionamentos 1:1, 1:N e N:N.
- Integridade referencial.
- Restrições de domínio e integridade.
- Comandos DDL e DML.
- Consultas utilizando `JOIN`.

---

**Projeto:** Banco de Dados — Clínica Médica  
**SGBD:** MySQL / MariaDB  
**Formato:** Script SQL (`.sql`)  
**Finalidade:** Acadêmica e didática.
